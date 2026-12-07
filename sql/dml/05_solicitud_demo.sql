CALL public."sp_CrearReservaCombinada"('Demo XA en vivo', '[
  {"hotel_id":1,"habitacion_id":101,"fecha_inicio":"2030-03-10","fecha_fin":"2030-03-12"},
  {"hotel_id":2,"habitacion_id":201,"fecha_inicio":"2030-03-10","fecha_fin":"2030-03-12"},
  {"hotel_id":3,"habitacion_id":301,"fecha_inicio":"2030-03-10","fecha_fin":"2030-03-12"}
]'::jsonb, NULL);
