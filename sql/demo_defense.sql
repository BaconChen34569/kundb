-- ============================================================
--  KUN-DB 答辩演示脚本（v1.1.1 定稿）
--  零 Python：整个演示就是这一份 SQL，按顺序发给服务端即可。
--
--  用法：先双击 start-kundb.bat 启动服务端（127.0.0.1:8020），再执行
--        python test_client.py < sql/demo_defense.sql
--        也可把各幕语句复制到 Qt 客户端逐个执行，边跑边讲。
--
--  覆盖《开发要求》：必选 6 组、可选加分 4 项、附加功能 1 全部 6 项，
--  并体现「SQL 规范」「索引动态维护」两条总体约束。
--  可重复执行：第 1 幕 DROP 首次报「库不存在」；若此前已建过 app 用户，
--  第 6 幕 CREATE USER 报「用户已存在」。两条均属正常，忽略即可。
-- ============================================================

-- 第 1 幕｜必选：建库、建表
DROP DATABASE demo
CREATE DATABASE demo
USE demo
CREATE TABLE student (id INT PRIMARY KEY, name VARCHAR NOT NULL, grade INT)
CREATE TABLE score (sid INT, cid INT, point INT)
CREATE TABLE course (cid INT, cname VARCHAR)
SHOW TABLES
DESC student

-- 第 2 幕｜必选：插入（含多行 VALUES）
INSERT INTO student VALUES (1,'zhangsan',90),(2,'lisi',85),(3,'wangwu',92)
INSERT INTO score VALUES (1,101,95),(1,102,88),(2,101,76),(3,102,99)
INSERT INTO course VALUES (101,'math'),(102,'physics')
SELECT * FROM student

-- 第 3 幕｜必选：单表查询（条件 / 排序 / 分页 / 聚合）
SELECT name, grade FROM student WHERE grade > 85
SELECT * FROM student ORDER BY grade DESC LIMIT 2
SELECT COUNT(*) FROM student

-- 第 4 幕｜必选：修改、删除（UPDATE 支持算术赋值）
UPDATE student SET grade = grade + 5 WHERE id = 2
SELECT * FROM student WHERE id = 2
DELETE FROM student WHERE id = 3
SELECT * FROM student
INSERT INTO student VALUES (3,'wangwu',92)

-- 第 5 幕｜必选：两表连接 + 视图；加分：三表连接
SELECT s.name, sc.point FROM student s, score sc WHERE s.id = sc.sid
SELECT s.name, c.cname, sc.point FROM student s, score sc, course c WHERE s.id = sc.sid AND sc.cid = c.cid
CREATE VIEW v_good AS SELECT s.name, sc.point FROM student s, score sc WHERE s.id = sc.sid AND sc.point > 80
SELECT * FROM v_good
DROP VIEW v_good

-- 第 6 幕｜必选：访问控制（库级 / 表级授权与回收）
CREATE USER 'app' IDENTIFIED BY 'app123'
GRANT SELECT ON demo.* TO 'app'
GRANT INSERT ON demo.student TO 'app'
REVOKE INSERT ON demo.student FROM 'app'
-- 现场可用 app/app123 重新登录，验证越权的 INSERT / DDL 被拒绝

-- 第 7 幕｜加分：索引与动态维护（UPDATE 后索引仍生效）
CREATE INDEX idx_grade ON student (grade)
SHOW INDEX FROM student
SELECT * FROM student WHERE grade = 90
UPDATE student SET grade = 95 WHERE id = 1
SELECT * FROM student WHERE grade = 95
DROP INDEX idx_grade ON student

-- 第 8 幕｜加分：表空间管理（预分配 / 手动扩展 / 释放）
SHOW TABLESPACES
CREATE TABLESPACE ts_demo SIZE 524288 AUTOEXTEND ON
CREATE TABLE t_ts (id INT PRIMARY KEY, v VARCHAR) TABLESPACE ts_demo
INSERT INTO t_ts VALUES (1,'x')
SHOW TABLESPACE ts_demo
ALTER TABLESPACE ts_demo EXTEND 2
SHOW TABLESPACES
DROP TABLE t_ts
DROP TABLESPACE ts_demo

-- 第 9 幕｜加分：日志系统 WAL + 事务提交 / 回滚 / 检查点
SHOW WAL STATUS
BEGIN
INSERT INTO student VALUES (4,'david',77)
UPDATE student SET grade = grade + 1 WHERE id = 4
COMMIT
SHOW LOGS 8
BEGIN
DELETE FROM student WHERE id = 4
ROLLBACK
SELECT * FROM student
CHECKPOINT
SHOW WAL STATUS

-- 第 10 幕｜附加功能 1：优化数据库文件管理
-- 10.1 建表即预分配 256 个定长槽；SHOW TABLE FILE 看格式信息区
CREATE TABLE slots (id INT PRIMARY KEY, name VARCHAR, v INT)
SHOW TABLE FILE slots
-- 10.2 三段式文件：格式信息区 / 记录空间分配表 / 记录存储空间
INSERT INTO slots VALUES (1,'aaa',10),(2,'bbb',20),(3,'ccc',30)
SHOW FILE MAP slots 8
-- 10.3 删除只做 DELETED 标记，不移动数据（bbb 还原封不动）
DELETE FROM slots WHERE id = 2
SHOW FILE MAP slots 8
-- 10.4 插入复用第一个空位：物理顺序变成 1 / 4 / 3
INSERT INTO slots VALUES (4,'ddd',40)
SELECT * FROM slots
SHOW FILE MAP slots 8
-- 10.5 更新在原来的记录位置原地修改，槽位不变
UPDATE slots SET v = v + 5 WHERE id = 1
SHOW FILE MAP slots 8
-- 10.6 表文件自动扩展：插满初始槽位后扩容；OPTIMIZE 回收空位
CREATE TABLE big (id INT PRIMARY KEY, txt VARCHAR)
INSERT INTO big VALUES (1,'r1'),(2,'r2'),(3,'r3'),(4,'r4'),(5,'r5'),(6,'r6'),(7,'r7'),(8,'r8'),(9,'r9'),(10,'r10'),(11,'r11'),(12,'r12'),(13,'r13'),(14,'r14'),(15,'r15'),(16,'r16'),(17,'r17'),(18,'r18'),(19,'r19'),(20,'r20'),(21,'r21'),(22,'r22'),(23,'r23'),(24,'r24'),(25,'r25'),(26,'r26'),(27,'r27'),(28,'r28'),(29,'r29'),(30,'r30'),(31,'r31'),(32,'r32'),(33,'r33'),(34,'r34'),(35,'r35'),(36,'r36'),(37,'r37'),(38,'r38'),(39,'r39'),(40,'r40'),(41,'r41'),(42,'r42'),(43,'r43'),(44,'r44'),(45,'r45'),(46,'r46'),(47,'r47'),(48,'r48'),(49,'r49'),(50,'r50'),(51,'r51'),(52,'r52'),(53,'r53'),(54,'r54'),(55,'r55'),(56,'r56'),(57,'r57'),(58,'r58'),(59,'r59'),(60,'r60'),(61,'r61'),(62,'r62'),(63,'r63'),(64,'r64'),(65,'r65'),(66,'r66'),(67,'r67'),(68,'r68'),(69,'r69'),(70,'r70'),(71,'r71'),(72,'r72'),(73,'r73'),(74,'r74'),(75,'r75'),(76,'r76'),(77,'r77'),(78,'r78'),(79,'r79'),(80,'r80'),(81,'r81'),(82,'r82'),(83,'r83'),(84,'r84'),(85,'r85'),(86,'r86'),(87,'r87'),(88,'r88'),(89,'r89'),(90,'r90'),(91,'r91'),(92,'r92'),(93,'r93'),(94,'r94'),(95,'r95'),(96,'r96'),(97,'r97'),(98,'r98'),(99,'r99'),(100,'r100'),(101,'r101'),(102,'r102'),(103,'r103'),(104,'r104'),(105,'r105'),(106,'r106'),(107,'r107'),(108,'r108'),(109,'r109'),(110,'r110'),(111,'r111'),(112,'r112'),(113,'r113'),(114,'r114'),(115,'r115'),(116,'r116'),(117,'r117'),(118,'r118'),(119,'r119'),(120,'r120'),(121,'r121'),(122,'r122'),(123,'r123'),(124,'r124'),(125,'r125'),(126,'r126'),(127,'r127'),(128,'r128'),(129,'r129'),(130,'r130'),(131,'r131'),(132,'r132'),(133,'r133'),(134,'r134'),(135,'r135'),(136,'r136'),(137,'r137'),(138,'r138'),(139,'r139'),(140,'r140'),(141,'r141'),(142,'r142'),(143,'r143'),(144,'r144'),(145,'r145'),(146,'r146'),(147,'r147'),(148,'r148'),(149,'r149'),(150,'r150'),(151,'r151'),(152,'r152'),(153,'r153'),(154,'r154'),(155,'r155'),(156,'r156'),(157,'r157'),(158,'r158'),(159,'r159'),(160,'r160'),(161,'r161'),(162,'r162'),(163,'r163'),(164,'r164'),(165,'r165'),(166,'r166'),(167,'r167'),(168,'r168'),(169,'r169'),(170,'r170'),(171,'r171'),(172,'r172'),(173,'r173'),(174,'r174'),(175,'r175'),(176,'r176'),(177,'r177'),(178,'r178'),(179,'r179'),(180,'r180'),(181,'r181'),(182,'r182'),(183,'r183'),(184,'r184'),(185,'r185'),(186,'r186'),(187,'r187'),(188,'r188'),(189,'r189'),(190,'r190'),(191,'r191'),(192,'r192'),(193,'r193'),(194,'r194'),(195,'r195'),(196,'r196'),(197,'r197'),(198,'r198'),(199,'r199'),(200,'r200'),(201,'r201'),(202,'r202'),(203,'r203'),(204,'r204'),(205,'r205'),(206,'r206'),(207,'r207'),(208,'r208'),(209,'r209'),(210,'r210'),(211,'r211'),(212,'r212'),(213,'r213'),(214,'r214'),(215,'r215'),(216,'r216'),(217,'r217'),(218,'r218'),(219,'r219'),(220,'r220'),(221,'r221'),(222,'r222'),(223,'r223'),(224,'r224'),(225,'r225'),(226,'r226'),(227,'r227'),(228,'r228'),(229,'r229'),(230,'r230'),(231,'r231'),(232,'r232'),(233,'r233'),(234,'r234'),(235,'r235'),(236,'r236'),(237,'r237'),(238,'r238'),(239,'r239'),(240,'r240'),(241,'r241'),(242,'r242'),(243,'r243'),(244,'r244'),(245,'r245'),(246,'r246'),(247,'r247'),(248,'r248'),(249,'r249'),(250,'r250'),(251,'r251'),(252,'r252'),(253,'r253'),(254,'r254'),(255,'r255'),(256,'r256'),(257,'r257'),(258,'r258'),(259,'r259'),(260,'r260')
SHOW TABLE FILE big
SELECT COUNT(*) FROM big
DELETE FROM big WHERE id > 5
OPTIMIZE TABLE big
SHOW TABLE FILE big

-- 收尾：确认数据仍在
SELECT * FROM student
SHOW DATABASES
SHOW TABLES
