import com.microsoft.sqlserver.jdbc.SQLServerXADataSource;
import javax.transaction.xa.XAResource;
import javax.transaction.xa.Xid;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

class PruebaXa {
    public static void main(String[] args) throws Exception {
        var origen = new SQLServerXADataSource();
        origen.setServerName("hotel_montanita_hostal");
        origen.setPortNumber(1433);
        origen.setDatabaseName("hotel_montanita");
        origen.setUser("sa");
        origen.setPassword(System.getenv("MSSQL_SA_PASSWORD"));
        origen.setEncrypt("true");
        origen.setTrustServerCertificate(true);
        origen.setLoginTimeout(5);

        byte[] id = UUID.randomUUID().toString().getBytes(StandardCharsets.US_ASCII);
        Xid xid = new Xid() {
            public int getFormatId() { return 6; }
            public byte[] getGlobalTransactionId() { return id.clone(); }
            public byte[] getBranchQualifier() { return new byte[] {3}; }
        };

        var conexionXa = origen.getXAConnection();
        try (var conexion = conexionXa.getConnection();
             var consulta = conexion.createStatement()) {
            XAResource xa = conexionXa.getXAResource();
            boolean activa = false;
            boolean iniciada = false;
            try {
                xa.start(xid, XAResource.TMNOFLAGS);
                iniciada = activa = true;
                int filas = consulta.executeUpdate(
                    "UPDATE dbo.habitaciones SET tarifa_noche = tarifa_noche " +
                    "WHERE habitacion_id = 301 AND hotel_id = 3"
                );
                if (filas != 1) {
                    throw new IllegalStateException("No se encontró la habitación 301");
                }
                xa.end(xid, XAResource.TMSUCCESS);
                activa = false;
                int voto = xa.prepare(xid);
                if (voto == XAResource.XA_RDONLY) {
                    iniciada = false;
                    throw new IllegalStateException("La rama votó solo lectura");
                }
                System.out.println("Montanita: XA PREPARE OK");
            } finally {
                if (iniciada) {
                    if (activa) {
                        try {
                            xa.end(xid, XAResource.TMFAIL);
                        } finally {
                            xa.rollback(xid);
                        }
                    } else {
                        xa.rollback(xid);
                    }
                    System.out.println("Montanita: XA ROLLBACK OK");
                }
            }
        } finally {
            conexionXa.close();
        }
    }
}