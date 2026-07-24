package usuarios;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Punto de entrada de la suite. Un solo @Test = un solo reporte HTML consolidado.
 * Uso: mvn test "-Dkarate.options=--tags @smoke"  |  mvn test -Dkarate.env=cert
 */
public class UsuariosRunner {

    @Test
    void testParallel() {
        Results results = Runner.path("classpath:features/usuarios")
                .parallel(5);                                        
        assertEquals(0, results.getFailCount(), results.getErrorMessages()); // sin esto Maven dice BUILD SUCCESS aunque fallen tests
    }
}

