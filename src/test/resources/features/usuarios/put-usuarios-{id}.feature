Feature: Actualizar usuarios en ServeRest API

  Como administrador del sistema
  Quiero actualizar la información de un usuario existente
  Para mantener los datos del sistema al día

  Background:
    * url baseUrl

  Scenario Outline: Actualizar <campo> de usuario existente
    * call read('classpath:helpers/crear-precondicion.feature')
    * set usuario.<campo> = '<valor>'
    Given path rutaUsuarios, idUsuario
    And request usuario
    When method PUT
    Then status 200
    And match response == schemaRespuesta
    And match response.message == 'Registro alterado com sucesso'
    * call read('classpath:helpers/eliminar-postcondicion.feature')

    @happyPath @smoke
    Examples:
      | campo  | valor              |
      | nome   | Nombre Actualizado |

    @happyPath
    Examples:
      | campo         | valor |
      | administrador | false |


  @happyPath @edge
  Scenario Outline: Actualizar con <descripcion> crea nuevo usuario (comportamiento upsert)
    * def usuario = generarUsuarioUnico()
    Given path rutaUsuarios, '<idValor>'
    And request usuario
    When method PUT
    Then status 201
    And match response == schemaCreacion
    And match response.message == 'Cadastro realizado com sucesso'
    And match response._id != '<idValor>'
    * def idUsuario = response._id
    * call read('classpath:helpers/eliminar-postcondicion.feature')

    Examples:
      | descripcion            | idValor          |
      | ID inexistente         | abcd1234efgh5678 |
      | ID de formato inválido | abc123           |

  @unhappyPath
  Scenario: Actualizar con email ya registrado en otro usuario
    * call read('classpath:helpers/crear-precondicion.feature')
    * def id1    = idUsuario
    * def email1 = usuario.email

    * call read('classpath:helpers/crear-precondicion.feature')
    * def id2 = idUsuario

    * set usuario.email = email1
    Given path rutaUsuarios, id2
    And request usuario
    When method PUT
    Then status 400
    And match response == schemaRespuesta
    And match response.message == 'Este email já está sendo usado'
    * def idUsuario = id1
    * call read('classpath:helpers/eliminar-postcondicion.feature')
    * def idUsuario = id2
    * call read('classpath:helpers/eliminar-postcondicion.feature')

  @unhappyPath
  Scenario: Actualizar usuario sin nombre retorna error de validación
    * call read('classpath:helpers/crear-precondicion.feature')
    * remove usuario.nome
    Given path rutaUsuarios, idUsuario
    And request usuario
    When method PUT
    Then status 400
    And match response.nome == 'nome é obrigatório'
    * call read('classpath:helpers/eliminar-postcondicion.feature')


