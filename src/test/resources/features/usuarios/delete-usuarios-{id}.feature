Feature: Eliminar usuarios en ServeRest API

  Como administrador del sistema
  Quiero eliminar usuarios del sistema mediante la API
  Para mantener la base de datos depurada y actualizada

  Background:
    * url baseUrl

  @happyPath @smoke
  Scenario: Eliminar usuario existente
    * call read('classpath:helpers/crear-precondicion.feature')
    Given path rutaUsuarios, idUsuario
    When method DELETE
    Then status 200
    And match response == schemaRespuesta
    And match response.message == 'Registro excluído com sucesso'

  @happyPath
  Scenario: Eliminar usuario y verificar que no existe después
    * call read('classpath:helpers/crear-precondicion.feature')
    Given path rutaUsuarios, idUsuario
    When method DELETE
    Then status 200

    Given path rutaUsuarios, idUsuario
    When method GET
    Then status 400
    And match response == schemaRespuesta
    And match response.message == 'Usuário não encontrado'

  @happyPath
  Scenario: Eliminar múltiples usuarios consecutivamente
    * call read('classpath:helpers/crear-precondicion.feature')
    * def id1 = idUsuario

    * call read('classpath:helpers/crear-precondicion.feature')
    * def id2 = idUsuario

    Given path rutaUsuarios, id1
    When method DELETE
    Then status 200
    And match response == schemaRespuesta

    Given path rutaUsuarios, id2
    When method DELETE
    Then status 200
    And match response == schemaRespuesta

  @edge
  Scenario Outline: Eliminar con <descripcion> retorna sin registros eliminados
    Given path rutaUsuarios, '<idValor>'
    When method DELETE
    Then status 200
    And match response == schemaRespuesta
    And match response.message == 'Nenhum registro excluído'

    Examples:
      | descripcion            | idValor          |
      | ID inexistente         | abcd1234efgh5678 |
      | ID de formato inválido | abc123           |

  @unhappyPath
  Scenario: Eliminar sin especificar ID retorna método no permitido
    Given path rutaUsuarios
    When method DELETE
    Then status 405

