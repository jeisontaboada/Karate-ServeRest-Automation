function fn() {
  var env = karate.env || 'int';

  var ambientesValidos = ['int', 'cert', 'prod'];
  if (ambientesValidos.indexOf(env) === -1) {
    throw 'Ambiente desconocido: "' + env + '". Válidos: ' + ambientesValidos; // fail-fast: evita correr contra URL inválida
  }

  var config = {
    baseUrl:             'https://serverest.dev',
    rutaUsuarios:        '/usuarios',
    generarUsuarioUnico: read('classpath:helpers/data-helper.js'),           // carga la función de generación de datos
    schemaUsuario:       read('classpath:helpers/schemas/usuario.schema.json'),  // schemas para validar estructura del response
    schemaCreacion:      read('classpath:helpers/schemas/creacion.schema.json'),
    schemaRespuesta:     read('classpath:helpers/schemas/respuesta.schema.json'),
    schemaListar:        read('classpath:helpers/schemas/listar.schema.json')
  };

  karate.configure('connectTimeout', 10000);
  karate.configure('readTimeout',    10000);
  karate.configure('charset', null);         // evita que ServeRest rechace por charset=UTF-8 en Content-Type
  karate.configure('headers', { 'Accept': 'application/json', 'Content-Type': 'application/json' }); // headers en todas las requests

  karate.log('Ambiente:', env, '| URL:', config.baseUrl); // trazabilidad en consola y pipeline

  return config;
}

