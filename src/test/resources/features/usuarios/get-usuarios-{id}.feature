Feature: Buscar usuarios por ID en ServeRest API

  Como administrador del sistema
  Quiero buscar un usuario específico por su identificador
  Para consultar y verificar sus datos registrados

  Background:
    * url baseUrl

  @happyPath @smoke 
  Scenario: Buscar usuario existente por ID válido
    * call read('classpath:helpers/crear-precondicion.feature')
    Given path rutaUsuarios, idUsuario
    When method GET
    Then status 200
    And match response == schemaUsuario
    And match response._id == idUsuario
    * call read('classpath:helpers/eliminar-postcondicion.feature')

  @happyPath
  Scenario: Buscar usuario y verificar estructura de respuesta
    * call read('classpath:helpers/crear-precondicion.feature')
    Given path rutaUsuarios, idUsuario
    When method GET
    Then status 200
    And match response == schemaUsuario
    And match response.nome == usuario.nome
    And match response.email == usuario.email
    And match response.administrador == usuario.administrador
    * call read('classpath:helpers/eliminar-postcondicion.feature')

  @unhappyPath
  Scenario: Buscar usuario con ID de formato inválido
    * def idInvalido = 'abc123'
    Given path rutaUsuarios, idInvalido
    When method GET
    Then status 400
    And match response == { id: '#string' }

  @unhappyPath
  Scenario: Buscar usuario con ID válido pero inexistente
    * def idInexistente = 'abcd1234efgh5678'
    Given path rutaUsuarios, idInexistente
    When method GET
    Then status 400
    And match response == schemaRespuesta
    And match response.message == 'Usuário não encontrado'

