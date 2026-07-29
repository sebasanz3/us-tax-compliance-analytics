Windows PowerShell
Copyright (C) Microsoft Corporation. All rights reserved.

PS C:\Users\sebas> mysql --local-infile=1 -u root -p
mysql : El término 'mysql' no se reconoce como nombre de un cmdlet, función, archivo de script o programa ejecutable.
Compruebe si escribió correctamente el nombre o, si incluyó una ruta de acceso, compruebe que dicha ruta es correcta e
inténtelo de nuevo.
En línea: 1 Carácter: 1
+ mysql --local-infile=1 -u root -p
+ ~~~~~
    + CategoryInfo          : ObjectNotFound: (mysql:String) [], CommandNotFoundException
    + FullyQualifiedErrorId : CommandNotFoundException

PS C:\Users\sebas> cd "C:\Program Files\MySQL\MySQL Server 8.0\bin"
PS C:\Program Files\MySQL\MySQL Server 8.0\bin> .\mysql --local-infile=1 -u root -p
Enter password: ***********
Welcome to the MySQL monitor.  Commands end with ; or \g.
Your MySQL connection id is 13
Server version: 8.0.46 MySQL Community Server - GPL

Copyright (c) 2000, 2026, Oracle and/or its affiliates.

Oracle is a registered trademark of Oracle Corporation and/or its
affiliates. Other names may be trademarks of their respective
owners.

Type 'help;' or '\h' for help. Type '\c' to clear the current input statement.

mysql> USE portfolio_cumplimiento;
Database changed
mysql> LOAD DATA LOCAL INFILE 'C:/Users/sebas/Documents/Proyectos/Analisis financiero impositivo US/dataset_cumplimiento_fiscal.csv'
    -> INTO TABLE registros_fiscales
    -> FIELDS TERMINATED BY ','
    -> ENCLOSED BY '"'
    -> LINES TERMINATED BY '\n'
    -> IGNORE 1 ROWS
    -> (ID_Cliente, Tipo_Formulario, Nivel_Complejidad, Errores_Detectados, @var1, @var2, @var3, @var4, @var5)
    -> SET
    ->     Fecha_Recepcion_Documentos = NULLIF(@var1, ''),
    ->     Fecha_Fin_Preparacion = NULLIF(@var2, ''),
    ->     Fecha_Fin_Revision = NULLIF(@var3, ''),
    ->     Fecha_Presentacion_Final = NULLIF(@var4, ''),
    ->     Deadline_Regulatorio = NULLIF(@var5, '');
ERROR 2 (HY000): File 'C:\Users\sebas\Documents\Proyectos\Analisis financiero impositivo US\dataset_cumplimiento_fiscal.csv' not found (OS errno 2 - No such file or directory)
mysql> LOAD DATA LOCAL INFILE 'C:/Users/sebas/Documents/Proyectos/Analisis financiero impositivo US/dataset_cumplimiento_fiscal.csv'
    -> INTO TABLE registros_fiscales
    -> FIELDS TERMINATED BY ','
    -> ENCLOSED BY '"'
    -> LINES TERMINATED BY '\n'
    -> IGNORE 1 ROWS
    -> (ID_Cliente, Tipo_Formulario, Nivel_Complejidad, Errores_Detectados, @var1, @var2, @var3, @var4, @var5)
    -> SET
    ->     Fecha_Recepcion_Documentos = NULLIF(@var1, ''),
    ->     Fecha_Fin_Preparacion = NULLIF(@var2, ''),
    ->     Fecha_Fin_Revision = NULLIF(@var3, ''),
    ->     Fecha_Presentacion_Final = NULLIF(@var4, ''),
    ->     Deadline_Regulatorio = NULLIF(@var5, '');
Query OK, 5000 rows affected, 5000 warnings (0.06 sec)
Records: 5000  Deleted: 0  Skipped: 0  Warnings: 5000

mysql> SHOW WARNINGS LIMIT 5;
+---------+------+----------------------------------------------------------------------------------------------------------------+
| Level   | Code | Message                                                                                                        |
+---------+------+----------------------------------------------------------------------------------------------------------------+
' at row 1 is deprecated. Prefer the standard ' '. |datetime value '2026-04-15
' at row 2 is deprecated. Prefer the standard ' '. |datetime value '2026-04-15
' at row 3 is deprecated. Prefer the standard ' '. |datetime value '2026-03-03
' at row 4 is deprecated. Prefer the standard ' '. |datetime value '2026-03-03
' at row 5 is deprecated. Prefer the standard ' '. |datetime value '2026-04-15
+---------+------+----------------------------------------------------------------------------------------------------------------+
5 rows in set (0.00 sec)

mysql> SELECT
    ->     Tipo_Formulario,
    ->     COUNT(*) as Declaraciones_Pendientes
    -> FROM registros_fiscales
    -> WHERE Fecha_Presentacion_Final IS NULL
    -> GROUP BY Tipo_Formulario
    -> ORDER BY Declaraciones_Pendientes DESC;
+-----------------+--------------------------+
| Tipo_Formulario | Declaraciones_Pendientes |
+-----------------+--------------------------+
| 1040            |                      112 |
| 1065            |                       86 |
| 1120            |                       52 |
+-----------------+--------------------------+
3 rows in set (0.01 sec)

mysql> SELECT
    ->     Tipo_Formulario,
    ->     Nivel_Complejidad,
    ->     COUNT(*) AS Casos_Pendientes,
    ->     ROUND(AVG(Errores_Detectados), 2) AS Promedio_Errores
    -> FROM registros_fiscales
    -> WHERE Fecha_Presentacion_Final IS NULL
    -> GROUP BY Tipo_Formulario, Nivel_Complejidad
    -> ORDER BY Promedio_Errores DESC;
+-----------------+-------------------+------------------+------------------+
| Tipo_Formulario | Nivel_Complejidad | Casos_Pendientes | Promedio_Errores |
+-----------------+-------------------+------------------+------------------+
| 1040            | Baja              |               41 |             1.95 |
| 1065            | Baja              |               35 |             1.77 |
| 1120            | Media             |               26 |             1.69 |
| 1120            | Baja              |               22 |             1.68 |
| 1065            | Media             |               35 |             1.60 |
| 1040            | Media             |               46 |             1.37 |
| 1040            | Alta              |               25 |             1.20 |
| 1065            | Alta              |               16 |             1.19 |
| 1120            | Alta              |                4 |             0.75 |
+-----------------+-------------------+------------------+------------------+
9 rows in set (0.01 sec)

mysql> SELECT
    ->     ID_Cliente,
    ->     Tipo_Formulario,
    ->     Fecha_Fin_Preparacion,
    ->     Fecha_Fin_Revision
    -> FROM registros_fiscales
    -> WHERE Fecha_Fin_Revision < Fecha_Fin_Preparacion;
+------------+-----------------+-----------------------+--------------------+
| ID_Cliente | Tipo_Formulario | Fecha_Fin_Preparacion | Fecha_Fin_Revision |
+------------+-----------------+-----------------------+--------------------+
| CL-00048   | 1065            | 2026-02-27            | 2026-02-22         |
| CL-00114   | 1120            | 2026-04-03            | 2026-03-29         |
| CL-00120   | 1065            | 2026-02-24            | 2026-02-19         |
| CL-00151   | 1120            | 2026-03-29            | 2026-03-24         |
| CL-00202   | 1040            | 2026-04-11            | 2026-04-06         |
| CL-00258   | 1065            | 2026-01-11            | 2026-01-06         |
| CL-00288   | 1065            | 2026-01-05            | 2025-12-31         |
| CL-00315   | 1120            | 2026-04-01            | 2026-03-27         |
| CL-00334   | 1040            | 2026-02-19            | 2026-02-14         |
| CL-00418   | 1040            | 2026-02-16            | 2026-02-11         |
| CL-00420   | 1065            | 2026-01-06            | 2026-01-01         |
| CL-00424   | 1040            | 2026-03-11            | 2026-03-06         |
| CL-00482   | 1065            | 2026-01-10            | 2026-01-05         |
| CL-00684   | 1065            | 2026-01-12            | 2026-01-07         |
| CL-00694   | 1040            | 2026-04-06            | 2026-04-01         |
| CL-00728   | 1065            | 2026-01-31            | 2026-01-26         |
| CL-00746   | 1120            | 2026-03-04            | 2026-02-27         |
| CL-00776   | 1040            | 2026-03-09            | 2026-03-04         |
| CL-00803   | 1065            | 2026-02-22            | 2026-02-17         |
| CL-00852   | 1065            | 2026-01-24            | 2026-01-19         |
| CL-00925   | 1040            | 2026-04-08            | 2026-04-03         |
| CL-00964   | 1040            | 2026-03-31            | 2026-03-26         |
| CL-01014   | 1040            | 2026-04-06            | 2026-04-01         |
| CL-01131   | 1065            | 2026-02-03            | 2026-01-29         |
| CL-01160   | 1040            | 2026-03-01            | 2026-02-24         |
| CL-01187   | 1065            | 2026-02-23            | 2026-02-18         |
| CL-01216   | 1040            | 2026-03-19            | 2026-03-14         |
| CL-01272   | 1120            | 2026-03-01            | 2026-02-24         |
| CL-01280   | 1040            | 2026-02-27            | 2026-02-22         |
| CL-01289   | 1040            | 2026-02-26            | 2026-02-21         |
| CL-01396   | 1120            | 2026-03-29            | 2026-03-24         |
| CL-01478   | 1065            | 2026-01-30            | 2026-01-25         |
| CL-01561   | 1040            | 2026-02-22            | 2026-02-17         |
| CL-01627   | 1040            | 2026-03-07            | 2026-03-02         |
| CL-01638   | 1040            | 2026-04-03            | 2026-03-29         |
| CL-01732   | 1065            | 2026-02-05            | 2026-01-31         |
| CL-01850   | 1065            | 2026-02-08            | 2026-02-03         |
| CL-01934   | 1065            | 2026-01-18            | 2026-01-13         |
| CL-02010   | 1040            | 2026-03-03            | 2026-02-26         |
| CL-02013   | 1120            | 2026-03-17            | 2026-03-12         |
| CL-02156   | 1040            | 2026-03-13            | 2026-03-08         |
| CL-02284   | 1040            | 2026-02-23            | 2026-02-18         |
| CL-02285   | 1040            | 2026-04-06            | 2026-04-01         |
| CL-02299   | 1040            | 2026-03-31            | 2026-03-26         |
| CL-02300   | 1040            | 2026-03-27            | 2026-03-22         |
| CL-02330   | 1040            | 2026-03-30            | 2026-03-25         |
| CL-02445   | 1040            | 2026-03-13            | 2026-03-08         |
| CL-02502   | 1065            | 2026-02-13            | 2026-02-08         |
| CL-02531   | 1065            | 2026-02-21            | 2026-02-16         |
| CL-02538   | 1040            | 2026-03-03            | 2026-02-26         |
| CL-02550   | 1040            | 2026-02-26            | 2026-02-21         |
| CL-02583   | 1065            | 2026-01-18            | 2026-01-13         |
| CL-02638   | 1065            | 2026-02-13            | 2026-02-08         |
| CL-02684   | 1040            | 2026-03-12            | 2026-03-07         |
| CL-02689   | 1040            | 2026-03-27            | 2026-03-22         |
| CL-02696   | 1065            | 2026-01-12            | 2026-01-07         |
| CL-02702   | 1120            | 2026-03-06            | 2026-03-01         |
| CL-02727   | 1040            | 2026-03-05            | 2026-02-28         |
| CL-02920   | 1040            | 2026-02-28            | 2026-02-23         |
| CL-02952   | 1065            | 2026-01-04            | 2025-12-30         |
| CL-02998   | 1040            | 2026-03-09            | 2026-03-04         |
| CL-03031   | 1040            | 2026-02-24            | 2026-02-19         |
| CL-03039   | 1040            | 2026-04-05            | 2026-03-31         |
| CL-03090   | 1040            | 2026-03-11            | 2026-03-06         |
| CL-03187   | 1040            | 2026-03-13            | 2026-03-08         |
| CL-03263   | 1040            | 2026-03-21            | 2026-03-16         |
| CL-03264   | 1040            | 2026-03-28            | 2026-03-23         |
| CL-03282   | 1040            | 2026-03-05            | 2026-02-28         |
| CL-03378   | 1040            | 2026-02-20            | 2026-02-15         |
| CL-03385   | 1040            | 2026-03-20            | 2026-03-15         |
| CL-03434   | 1040            | 2026-04-13            | 2026-04-08         |
| CL-03436   | 1040            | 2026-03-10            | 2026-03-05         |
| CL-03564   | 1040            | 2026-02-21            | 2026-02-16         |
| CL-03576   | 1040            | 2026-03-12            | 2026-03-07         |
| CL-03610   | 1120            | 2026-03-03            | 2026-02-26         |
| CL-03653   | 1120            | 2026-04-05            | 2026-03-31         |
| CL-03687   | 1120            | 2026-03-18            | 2026-03-13         |
| CL-03914   | 1120            | 2026-02-20            | 2026-02-15         |
| CL-03957   | 1120            | 2026-03-04            | 2026-02-27         |
| CL-03960   | 1040            | 2026-03-09            | 2026-03-04         |
| CL-03968   | 1040            | 2026-03-26            | 2026-03-21         |
| CL-04103   | 1065            | 2026-02-17            | 2026-02-12         |
| CL-04210   | 1040            | 2026-03-27            | 2026-03-22         |
| CL-04235   | 1040            | 2026-02-25            | 2026-02-20         |
| CL-04339   | 1040            | 2026-02-19            | 2026-02-14         |
| CL-04358   | 1065            | 2026-02-18            | 2026-02-13         |
| CL-04370   | 1040            | 2026-03-10            | 2026-03-05         |
| CL-04395   | 1120            | 2026-02-25            | 2026-02-20         |
| CL-04589   | 1065            | 2026-02-22            | 2026-02-17         |
| CL-04657   | 1120            | 2026-03-27            | 2026-03-22         |
| CL-04667   | 1040            | 2026-04-01            | 2026-03-27         |
| CL-04682   | 1040            | 2026-03-26            | 2026-03-21         |
| CL-04806   | 1065            | 2026-02-17            | 2026-02-12         |
| CL-04808   | 1120            | 2026-04-01            | 2026-03-27         |
| CL-04830   | 1065            | 2026-01-23            | 2026-01-18         |
| CL-04884   | 1040            | 2026-04-08            | 2026-04-03         |
| CL-04908   | 1040            | 2026-03-26            | 2026-03-21         |
| CL-04926   | 1040            | 2026-03-15            | 2026-03-10         |
| CL-04948   | 1065            | 2026-01-19            | 2026-01-14         |
| CL-04978   | 1040            | 2026-04-13            | 2026-04-08         |
+------------+-----------------+-----------------------+--------------------+
100 rows in set (0.00 sec)

mysql> UPDATE registros_fiscales
    -> SET Fecha_Fin_Revision = DATE_ADD(Fecha_Fin_Preparacion, INTERVAL 1 DAY)
    -> WHERE Fecha_Fin_Revision < Fecha_Fin_Preparacion;
Query OK, 100 rows affected (0.01 sec)
Rows matched: 100  Changed: 100  Warnings: 0

mysql> SELECT COUNT(*) AS Registros_Con_Error
    -> FROM registros_fiscales
    -> WHERE Fecha_Fin_Revision < Fecha_Fin_Preparacion;
+---------------------+
| Registros_Con_Error |
+---------------------+
|                   0 |
+---------------------+
1 row in set (0.01 sec)

mysql>