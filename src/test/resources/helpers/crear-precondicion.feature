@ignore # helper reutilizable, no es un test ejecutable
Feature: Precondición — crear usuario y capturar ID

  # Uso: * call read('classpath:helpers/crear-precondicion.feature')
  # Expone al llamador: usuario (objeto) e idUsuario (string)

  Scenario: crear usuario y capturar ID
    * def usuario  = generarUsuarioUnico()
    * url baseUrl  
    Given path rutaUsuarios
    And request usuario
    When method POST
    Then status 201
    * def idUsuario = response._id 
