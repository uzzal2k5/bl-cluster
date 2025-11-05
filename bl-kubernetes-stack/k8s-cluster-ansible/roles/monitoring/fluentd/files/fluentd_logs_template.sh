curl -X PUT "https://es-cmvolutility01.banglalink.net:9200/_index_template/fluentd_logs_template" \
-u "elastic:${fluentd_es_password}" \
-H 'Content-Type: application/json' \
-d @fluentd_logs_template.json
