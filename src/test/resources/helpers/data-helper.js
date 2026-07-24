// Genera un objeto de usuario con datos únicos por invocación (timestamp + random)
function fn() {
  var ts  = java.lang.System.currentTimeMillis(); // único por milisegundo; Karate corre en la JVM → acceso a clases Java
  var rnd = Math.floor(Math.random() * 10000);    // capa extra de unicidad para ejecución paralela

  return {
    nome:          'User ' + ts,
    email:         'user' + ts + rnd + '@test.com', // email nunca se repite → evita conflictos entre tests
    password:      'Test@1234',
    administrador: 'true' // string, no booleano — ServeRest lo espera así
  };
}

