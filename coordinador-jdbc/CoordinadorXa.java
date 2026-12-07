import com.microsoft.sqlserver.jdbc.SQLServerXADataSource;
import com.mysql.cj.jdbc.MysqlXADataSource;
import org.postgresql.xa.PGXADataSource;

import java.nio.ByteBuffer;
import java.sql.Connection;
import java.sql.Date;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import javax.sql.XAConnection;
import javax.sql.XADataSource;
import javax.transaction.xa.XAResource;
import javax.transaction.xa.Xid;

public class CoordinadorXa {
    record Tramo(int hotel, int habitacion, Date inicio, Date fin) {}

    static String secreto(String nombre) {
        String valor = System.getenv(nombre);
        if (valor == null || valor.isBlank()) {
            throw new IllegalArgumentException("Falta " + nombre);
        }
        return valor;
    }

    static XADataSource origen(int hotel) {
        return switch (hotel) {
            case 1 -> {
                var ds = new PGXADataSource();
                ds.setServerNames(new String[]{"manta"});
                ds.setDatabaseName("hotel_manta");
                ds.setUser("hotel_admin");
                ds.setPassword(secreto("POSTGRES_PASSWORD"));
                yield ds;
            }
            case 2 -> {
                var ds = new MysqlXADataSource();
                ds.setURL("jdbc:mysql://crucita:3306/hotel_crucita?connectTimeout=5000");
                ds.setUser("hotel_app");
                ds.setPassword(secreto("MYSQL_PASSWORD"));
                yield ds;
            }
            case 3 -> {
                var ds = new SQLServerXADataSource();
                ds.setServerName("hotel_montanita_hostal");
                ds.setPortNumber(1433);
                ds.setDatabaseName("hotel_montanita");
                ds.setUser("sa");
                ds.setPassword(secreto("MSSQL_SA_PASSWORD"));
                ds.setEncrypt("true");
                ds.setTrustServerCertificate(true);
                ds.setLoginTimeout(5);
                yield ds;
            }
            default -> throw new IllegalArgumentException("Sede desconocida: " + hotel);
        };
    }

    static Xid xid(long solicitud, int hotel) {
        byte[] global = ByteBuffer.allocate(12).putInt(0x47365841).putLong(solicitud).array();
        return new Xid() {
            public int getFormatId() { return 6001; }
            public byte[] getGlobalTransactionId() { return global.clone(); }
            public byte[] getBranchQualifier() { return new byte[]{(byte) hotel}; }
        };
    }

    static boolean igual(Xid a, Xid b) {
        return a.getFormatId() == b.getFormatId()
            && Arrays.equals(a.getGlobalTransactionId(), b.getGlobalTransactionId())
            && Arrays.equals(a.getBranchQualifier(), b.getBranchQualifier());
    }

    static final class Rama implements AutoCloseable {
        final XAConnection sesion;
        final Connection db;
        final XAResource xa;
        final Xid id;
        boolean iniciada;
        boolean activa;

        Rama(int hotel, long solicitud) throws Exception {
            id = xid(solicitud, hotel);
            sesion = origen(hotel).getXAConnection();
            try {
                db = sesion.getConnection();
                xa = sesion.getXAResource();
            } catch (Exception e) {
                sesion.close();
                throw e;
            }
        }

        void iniciar() throws Exception {
            xa.start(id, XAResource.TMNOFLAGS);
            iniciada = activa = true;
        }

        void preparar() throws Exception {
            xa.end(id, XAResource.TMSUCCESS);
            activa = false;
            if (xa.prepare(id) != XAResource.XA_OK) {
                iniciada = false;
                throw new SQLException("Una sede no preparó su escritura");
            }
        }

        void resolverPreparada(boolean confirmar) throws Exception {
            boolean encontrada = false;
            Xid[] lote = xa.recover(XAResource.TMSTARTRSCAN);
            try {
                while (lote.length > 0 && !encontrada) {
                    encontrada = Arrays.stream(lote).anyMatch(x -> igual(x, id));
                    if (!encontrada) {
                        lote = xa.recover(XAResource.TMNOFLAGS);
                    }
                }
            } finally {
                Xid[] ultimo = xa.recover(XAResource.TMENDRSCAN);
                encontrada |= Arrays.stream(ultimo).anyMatch(x -> igual(x, id));
            }
            if (encontrada) {
                if (confirmar) xa.commit(id, false);
                else xa.rollback(id);
            }
        }

        void revertirIntento() throws Exception {
            if (!iniciada) return;
            if (activa) {
                xa.end(id, XAResource.TMFAIL);
                activa = false;
            }
            xa.rollback(id);
            iniciada = false;
        }

        public void close() throws SQLException {
            try {
                db.close();
            } finally {
                sesion.close();
            }
        }
    }

    static void reservar(Connection db, String huesped, Tramo tramo) throws Exception {
        String esquema = switch (tramo.hotel()) {
            case 1 -> "public";
            case 2 -> "hotel_crucita";
            case 3 -> "dbo";
            default -> throw new IllegalArgumentException("Sede inválida");
        };
        boolean sqlServer = tramo.hotel() == 3;
        String bloqueo = sqlServer ? " WITH (UPDLOCK, HOLDLOCK)" : "";
        String finalConsulta = sqlServer ? "" : " FOR UPDATE";

        try (var q = db.prepareStatement(
                "SELECT activa FROM " + esquema + ".habitaciones" + bloqueo
                + " WHERE hotel_id = ? AND habitacion_id = ?" + finalConsulta)) {
            q.setInt(1, tramo.hotel());
            q.setInt(2, tramo.habitacion());
            try (var r = q.executeQuery()) {
                if (!r.next() || !r.getBoolean(1)) {
                    throw new IllegalStateException("Habitación inexistente o inactiva: " + tramo);
                }
            }
        }

        try (var q = db.prepareStatement(
                "SELECT reserva_id FROM " + esquema + ".reservas" + bloqueo
                + " WHERE hotel_id = ? AND habitacion_id = ?"
                + " AND UPPER(estado) <> 'CANCELADA'"
                + " AND fecha_inicio < ? AND fecha_fin > ?" + finalConsulta)) {
            q.setInt(1, tramo.hotel());
            q.setInt(2, tramo.habitacion());
            q.setDate(3, tramo.fin());
            q.setDate(4, tramo.inicio());
            try (var r = q.executeQuery()) {
                if (r.next()) throw new IllegalStateException("Habitación ocupada: " + tramo);
            }
        }

        try (var q = db.prepareStatement(
                "INSERT INTO " + esquema + ".reservas"
                + " (hotel_id, habitacion_id, huesped_nombre, fecha_inicio, fecha_fin, estado)"
                + " VALUES (?, ?, ?, ?, ?, 'CONFIRMADA')")) {
            q.setInt(1, tramo.hotel());
            q.setInt(2, tramo.habitacion());
            q.setString(3, huesped);
            q.setDate(4, tramo.inicio());
            q.setDate(5, tramo.fin());
            if (q.executeUpdate() != 1) throw new SQLException("No se insertó la reserva");
        }
    }

    public static void main(String[] args) throws Exception {
        long solicitud = Long.parseLong(secreto("SOLICITUD_ID"));
        String modo = System.getenv().getOrDefault("MODO", "revertir");
        if (!List.of("confirmar", "revertir").contains(modo)) {
            throw new IllegalArgumentException("MODO debe ser confirmar o revertir");
        }

        try (var control = DriverManager.getConnection(
                "jdbc:postgresql://manta:5432/hotel_manta?connectTimeout=5",
                "hotel_admin", secreto("POSTGRES_PASSWORD"))) {
            try (var q = control.prepareStatement(
                    "SELECT pg_try_advisory_lock(hashtextextended(?, 0))")) {
                q.setString(1, "grupo6:reserva:" + solicitud);
                try (var r = q.executeQuery()) {
                    r.next();
                    if (!r.getBoolean(1)) throw new IllegalStateException("Solicitud en proceso");
                }
            }

            String huesped;
            String decision;
            var tramos = new ArrayList<Tramo>();
            try (var q = control.prepareStatement("""
                    SELECT s.huesped_nombre, s.estado, d.decision,
                           t.hotel_id, t.habitacion_id, t.fecha_inicio, t.fecha_fin
                    FROM public.solicitudes_reserva_combinada s
                    LEFT JOIN public.decisiones_reserva_2pc d USING (solicitud_id)
                    CROSS JOIN LATERAL jsonb_to_recordset(s.tramos) AS t(
                        hotel_id int, habitacion_id int, fecha_inicio date, fecha_fin date)
                    WHERE s.solicitud_id = ?
                    ORDER BY t.hotel_id, t.habitacion_id, t.fecha_inicio
                    """)) {
                q.setLong(1, solicitud);
                try (var r = q.executeQuery()) {
                    if (!r.next()) throw new IllegalArgumentException("Solicitud inexistente");
                    huesped = r.getString(1);
                    String estado = r.getString(2);
                    if (!estado.equals("PENDIENTE")) {
                        System.out.println("Solicitud " + solicitud + ": " + estado);
                        return;
                    }
                    decision = r.getString(3);
                    do {
                        tramos.add(new Tramo(r.getInt(4), r.getInt(5), r.getDate(6), r.getDate(7)));
                    } while (r.next());
                }
            }

            Map<Integer, Rama> ramas = new LinkedHashMap<>();
            try {
                for (int hotel : tramos.stream().map(Tramo::hotel).distinct().toList()) {
                    ramas.put(hotel, new Rama(hotel, solicitud));
                }

                if (decision == null) {
                    for (var rama : ramas.values()) rama.resolverPreparada(false);

                    Exception rechazo = null;
                    try {
                        for (var rama : ramas.values()) rama.iniciar();
                        for (var tramo : tramos) reservar(ramas.get(tramo.hotel()).db, huesped, tramo);
                        for (var entrada : ramas.entrySet()) {
                            entrada.getValue().preparar();
                            System.out.println("Sede " + entrada.getKey() + ": XA PREPARE OK");
                        }
                    } catch (Exception e) {
                        rechazo = e;
                    }

                    decision = rechazo == null && modo.equals("confirmar")
                            ? "CONFIRMAR" : "REVERTIR";
                    try (var q = control.prepareStatement(
                            "INSERT INTO public.decisiones_reserva_2pc (solicitud_id, decision)"
                            + " VALUES (?, ?)")) {
                        q.setLong(1, solicitud);
                        q.setString(2, decision);
                        q.executeUpdate();
                    }

                    if ("CONFIRMAR".equals(decision)
                            && "1".equals(System.getenv("SIMULAR_CAIDA_2PC"))) {
                        System.out.println("Fallo simulado: decisión CONFIRMAR guardada. Solicitud " + solicitud);
                        System.out.flush();
                        Runtime.getRuntime().halt(70);
                    }

                    if (rechazo != null) {
                        System.err.println("Motivo de reversión: " + rechazo.getMessage());
                    }

                    for (var rama : ramas.values()) {
                        if (decision.equals("CONFIRMAR")) rama.xa.commit(rama.id, false);
                        else rama.revertirIntento();
                    }
                } else {
                    for (var rama : ramas.values()) {
                        rama.resolverPreparada(decision.equals("CONFIRMAR"));
                    }
                }

                String estado = decision.equals("CONFIRMAR") ? "CONFIRMADA" : "RECHAZADA";
                try (var q = control.prepareStatement(
                        "UPDATE public.solicitudes_reserva_combinada SET estado = ? WHERE solicitud_id = ?")) {
                    q.setString(1, estado);
                    q.setLong(2, solicitud);
                    q.executeUpdate();
                }
                System.out.println("Solicitud " + solicitud + ": " + estado + " (" + decision + ")");
            } finally {
                for (var rama : ramas.values()) {
                    try {
                        rama.close();
                    } catch (SQLException e) {
                        System.err.println("Error al cerrar una conexión XA: " + e.getMessage());
                    }
                }
            }
        }
    }
}