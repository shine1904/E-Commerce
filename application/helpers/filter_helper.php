<?php
if (!defined('BASEPATH')) exit('No direct script access allowed');

if (!function_exists('filter_input_data')) {
    /**
     * Lọc dữ liệu đầu vào: loại bỏ ký tự nguy hiểm, chống XSS, SQL Injection
     * @param string|array $data
     * @return string|array
     */
    function filter_input_data($data) {
        if (is_array($data)) {
            foreach ($data as $key => $value) {
                $data[$key] = filter_input_data($value);
            }
            return $data;
        }
        $data = trim($data);
        $data = strip_tags($data);
        $data = htmlspecialchars($data, ENT_QUOTES, 'UTF-8');
        $data = addslashes($data);
        return $data;
    }
}
