@ignore # helper de limpieza, no es un test ejecutable
Feature: Postcondición — eliminar usuario creado durante el test

  # Uso: * call read('classpath:helpers/eliminar-postcondicion.feature')
  # Requiere: idUsuario definido en el scope del llamador
  # Propósito: dejar la API pública limpia después de cada test

  Scenario: eliminar usuario por ID
    # scope aislado: necesita su propia URL igual que el helper de creación
    * url baseUrl
    Given path rutaUsuarios, idUsuario
    # construye /usuarios/{idUsuario}
    When method DELETE
    Then status 200
