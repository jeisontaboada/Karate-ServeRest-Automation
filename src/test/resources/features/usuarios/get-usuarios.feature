Feature: Listar usuarios en ServeRest API

  Como administrador del sistema
  Quiero obtener el listado de usuarios registrados
  Para consultar y gestionar la base de datos de usuarios

  Background:
    * url baseUrl

  @happyPath @smoke
  Scenario: Listar todos los usuarios
    Given path rutaUsuarios
    When method GET
    Then status 200
    And match response == schemaListar

  @happyPath
  Scenario: Verificar estructura de respuesta al listar usuarios
    * call read('classpath:helpers/crear-precondicion.feature')
    Given path rutaUsuarios
    When method GET
    Then status 200
    And match each response.usuarios contains schemaUsuario
    * call read('classpath:helpers/eliminar-postcondicion.feature')

  @happyPath
  Scenario: Listar usuarios con parámetro de búsqueda por ID
    * call read('classpath:helpers/crear-precondicion.feature')
    Given path rutaUsuarios
    And param _id = idUsuario
    When method GET
    Then status 200
    And match response.quantidade == 1
    And match response.usuarios[0]._id == idUsuario
    * call read('classpath:helpers/eliminar-postcondicion.feature')

  @happyPath
  Scenario: Listar usuarios administradores
    * call read('classpath:helpers/crear-precondicion.feature')
    Given path rutaUsuarios
    And param administrador = 'true'
    When method GET
    Then status 200
    And assert response.quantidade > 0
    And match each response.usuarios contains { administrador: 'true' }
    * call read('classpath:helpers/eliminar-postcondicion.feature')

