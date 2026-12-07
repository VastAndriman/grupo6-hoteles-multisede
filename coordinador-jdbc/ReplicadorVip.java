import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class ReplicadorVip {
    static final String CRUCITA = """
        INSERT INTO hotel_crucita.socios_vip
            (socio_id, nombre, nivel, descuento_pct)
        VALUES (?, ?, ?, ?) AS nuevo
        ON DUPLICATE KEY UPDATE
            nombre = nuevo.nombre, nivel = nuevo.nivel,
            descuento_pct = nuevo.descuento_pct
        """;

    static final String MONTANITA = """
        MERGE dbo.socios_vip WITH (HOLDLOCK) AS destino
        USING (VALUES (?, ?, ?, ?)) AS nuevo(socio_id, nombre, nivel, descuento_pct)
        ON destino.socio_id = nuevo.socio_id
        WHEN MATCHED THEN UPDATE SET
            nombre = nuevo.nombre, nivel = nuevo.nivel,
            descuento_pct = nuevo.descuento_pct
        WHEN NOT MATCHED THEN INSERT (socio_id, nombre, nivel, descuento_pct)
            VALUES (nuevo.socio_id, nuevo.nombre, nuevo.nivel, nuevo.descuento_pct);
        """;

    static void replicar(Connection manta, int hotel, String marca, String escritura)
            throws SQLException {
        String pendientes = """
            SELECT evento_id, socio_id, datos->>'nombre', datos->>'nivel',
                   (datos->>'descuento_pct')::numeric
            FROM public.cola_socios_vip
            WHERE NOT %s
            ORDER BY evento_id
            LIMIT 100
            """.formatted(marca);

        try (var consulta = manta.createStatement();
             var eventos = consulta.executeQuery(pendientes)) {
            if (!eventos.next()) return;

            var sesion = CoordinadorXa.origen(hotel).getXAConnection();
            try (var destino = sesion.getConnection();
                 var guardar = destino.prepareStatement(escritura);
                 var marcar = manta.prepareStatement(
                     "UPDATE public.cola_socios_vip SET " + marca + " = true WHERE evento_id = ?")) {
                destino.setAutoCommit(true);
                do {
                    long evento = eventos.getLong(1);
                    guardar.setInt(1, eventos.getInt(2));
                    guardar.setString(2, eventos.getString(3));
                    guardar.setString(3, eventos.getString(4));
                    guardar.setBigDecimal(4, eventos.getBigDecimal(5));
                    guardar.executeUpdate();

                    marcar.setLong(1, evento);
                    marcar.executeUpdate();
                    System.out.printf("VIP evento %d entregado a sede %d%n", evento, hotel);
                } while (eventos.next());
            } finally {
                sesion.close();
            }
        }
    }

    static void intentar(Connection manta, int hotel, String marca, String escritura)
            throws SQLException {
        try {
            replicar(manta, hotel, marca, escritura);
        } catch (SQLException e) {
            if (!manta.isValid(3)) throw e;
            System.err.printf("Sede %d: se reintentará la entrega (%s)%n",
                hotel, e.getMessage());
        }
    }

    public static void main(String[] args) throws Exception {
        try (var manta = DriverManager.getConnection(
                "jdbc:postgresql://manta:5432/hotel_manta?connectTimeout=5",
                "hotel_admin", CoordinadorXa.secreto("POSTGRES_PASSWORD"))) {
            try (var consulta = manta.createStatement();
                 var bloqueo = consulta.executeQuery("SELECT pg_try_advisory_lock(609001)")) {
                bloqueo.next();
                if (!bloqueo.getBoolean(1)) {
                    throw new IllegalStateException("Ya hay un replicador VIP activo");
                }
            }

            while (!Thread.currentThread().isInterrupted()) {
                intentar(manta, 2, "enviado_crucita", CRUCITA);
                intentar(manta, 3, "enviado_montanita", MONTANITA);
                Thread.sleep(3000);
            }
        }
    }
}