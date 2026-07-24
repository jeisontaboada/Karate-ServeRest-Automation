Feature: Crear usuarios en ServeRest API

    Como administrador del sistema
    Quiero registrar nuevos usuarios mediante la API
    Para ampliar la base de datos de usuarios del sistema

  Background:
    * url baseUrl

  Scenario Outline: Crear usuario <descripcion>
    * def usuario = generarUsuarioUnico()
    * set usuario.administrador = '<administrador>'
    Given path rutaUsuarios
    And request usuario
    When method POST
    Then status 201
    And match response == schemaCreacion
    And match response.message == 'Cadastro realizado com sucesso'
    * def idUsuario = response._id
    * call read('classpath:helpers/eliminar-postcondicion.feature')

    @happyPath @smoke
    Examples:
      | descripcion            | administrador |
      | como administrador     | true          |

    @happyPath
    Examples:
      | descripcion            | administrador |
      | como no administrador  | false         |

    @happyPath
  Scenario: Crear múltiples usuarios con emails únicos
    * def usuario1 = generarUsuarioUnico()
    * def usuario2 = generarUsuarioUnico()

    Given path rutaUsuarios
    And request usuario1
    When method POST
    Then status 201
    * def id1 = response._id

    Given path rutaUsuarios
    And request usuario2
    When method POST
    Then status 201
    * def id2 = response._id

    And assert id1 != id2
    * def idUsuario = id1
    * call read('classpath:helpers/eliminar-postcondicion.feature')
    * def idUsuario = id2
    * call read('classpath:helpers/eliminar-postcondicion.feature')

    @unhappyPath
  Scenario: Crear usuario con email duplicado
    * call read('classpath:helpers/crear-precondicion.feature')

    Given path rutaUsuarios
    And request usuario
    When method POST
    Then status 400
    And match response == schemaRespuesta
    And match response.message == 'Este email já está sendo usado'
    * call read('classpath:helpers/eliminar-postcondicion.feature')

    @unhappyPath @hola
  Scenario Outline: Crear usuario con <descripcion>
    * def usuario = generarUsuarioUnico()
    * <accion>
    Given path rutaUsuarios
    And request usuario
    When method POST
    Then status 400
    And match response.<campo> == '<mensajeEsperado>'

    Examples:
      | descripcion        | campo    | accion                               | mensajeEsperado                  |
      | nombre faltante    | nome     | remove usuario.nome                  | nome é obrigatório               |
      | email faltante     | email    | remove usuario.email                 | email é obrigatório              |
      | password faltante  | password | remove usuario.password              | password é obrigatório           |
      | email inválido     | email    | set usuario.email = 'emailinvalido'  | email deve ser um email válido   |
