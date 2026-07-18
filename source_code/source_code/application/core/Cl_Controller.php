<?php
class Cl_Controller extends CI_Controller {
    public function __construct() {
        parent::__construct();
        // SoftPOS (LATAM): forzar español en todo el panel. Se carga el archivo
        // de idioma de la app en español; las claves no traducidas caen al inglés
        // (autoload) como respaldo. No se toca $config['language'] para que las
        // librerías del sistema (pagination, upload, etc.) sigan funcionando.
        $this->lang->load('spanish', 'spanish');
        $this->db->query("SET sql_mode=(SELECT REPLACE(@@sql_mode, 'ONLY_FULL_GROUP_BY', ''));");
        
        $json_data = [
            "version" => "10.8"
        ];
        
        $this->session->set_userdata('system_version_number', $json_data['version']);
    }
}