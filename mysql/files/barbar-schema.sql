-- =====================================================================
-- barbar : قاعدة بيانات حجوزات محل حلاقة (MySQL 8)
-- تصميم وتنفيذ: أحمد صلاح · https://ahmedsalah-analyst.github.io/mysql.html
-- 8 جداول · 4 Views · 8 Triggers
-- الملف بيعمل داتابيز جديدة اسمها barbar_demo (مش بيلمس أي داتابيز عندك).
-- =====================================================================
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS `barbar_demo` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE `barbar_demo`;

-- ---------------------------------------------------------------------
-- الجداول
-- ---------------------------------------------------------------------
CREATE TABLE `حلاقين` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `اسم` varchar(70) NOT NULL,
  `تاريخ_الميلاد` date NOT NULL,
  `خبرة_قبل_التعيين` int NOT NULL DEFAULT '0' COMMENT 'سنين الخبرة قبل ما ييجي المحل',
  `تاريخ_التعيين` date NOT NULL COMMENT 'أول يوم في المحل',
  `هاتف_1` varchar(11) NOT NULL,
  `هاتف_2` varchar(11) DEFAULT NULL,
  `عنوان` varchar(100) NOT NULL,
  `نوع` enum('ذكر','أنثى') NOT NULL,
  `وظيفة` varchar(30) NOT NULL DEFAULT 'حلاق',
  `المرتب` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT 'شهري، 0 لو بالعمولة بس',
  `نسبة_العمولة` decimal(5,2) NOT NULL DEFAULT '0.00' COMMENT 'من 0 لـ 100، 0 لو مرتب بس',
  `نشط` tinyint(1) NOT NULL DEFAULT '1',
  `تاريخ_التسجيل` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`كود`),
  CONSTRAINT `حلاقين_chk_1` CHECK ((`خبرة_قبل_التعيين` >= 0)),
  CONSTRAINT `حلاقين_chk_2` CHECK ((`المرتب` >= 0)),
  CONSTRAINT `حلاقين_chk_3` CHECK ((`نسبة_العمولة` between 0 and 100)),
  CONSTRAINT `حلاقين_chk_4` CHECK (regexp_like(`هاتف_1`,_utf8mb4'^0[0-9]{9,10}$')),
  CONSTRAINT `حلاقين_chk_5` CHECK (((`هاتف_2` is null) or regexp_like(`هاتف_2`,_utf8mb4'^0[0-9]{9,10}$')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `عملاء` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `هاتف` varchar(11) NOT NULL,
  `اسم` varchar(140) NOT NULL,
  `تاريخ_التسجيل` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`كود`),
  UNIQUE KEY `uq_عملاء_هاتف` (`هاتف`),
  CONSTRAINT `عملاء_chk_1` CHECK (regexp_like(`هاتف`,_utf8mb4'^0[0-9]{9,10}$'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `الخدمات` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `الاسم` varchar(70) NOT NULL,
  `السعر` decimal(10,2) NOT NULL COMMENT 'السعر الحالي، والزيارة بتنسخه وقتها',
  `مدة_الخدمة` int NOT NULL COMMENT 'بالدقايق',
  `نشط` tinyint(1) NOT NULL DEFAULT '1',
  `تاريخ_التسجيل` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`كود`),
  UNIQUE KEY `uq_الخدمات_الاسم` (`الاسم`),
  CONSTRAINT `الخدمات_chk_1` CHECK ((`السعر` >= 0)),
  CONSTRAINT `الخدمات_chk_2` CHECK ((`مدة_الخدمة` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `الخصم` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `نسبة_الخصم` decimal(5,2) NOT NULL COMMENT 'من 0 لـ 100',
  `عملاء_كود` int DEFAULT NULL COMMENT 'فاضي = عرض لكل العملاء',
  `السبب` varchar(100) DEFAULT NULL,
  `من_تاريخ` date NOT NULL,
  `إلى_تاريخ` date DEFAULT NULL COMMENT 'فاضي = مفتوح',
  `تاريخ_التسجيل` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`كود`),
  KEY `fk_الخصم_عملاء` (`عملاء_كود`),
  CONSTRAINT `fk_الخصم_عملاء` FOREIGN KEY (`عملاء_كود`) REFERENCES `عملاء` (`كود`),
  CONSTRAINT `الخصم_chk_1` CHECK ((`نسبة_الخصم` between 0 and 100)),
  CONSTRAINT `الخصم_chk_2` CHECK (((`إلى_تاريخ` is null) or (`إلى_تاريخ` >= `من_تاريخ`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `الزيارات` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `الحالة` enum('محجوز','جاري','خلص','اتلغى','مجاش') NOT NULL DEFAULT 'محجوز',
  `موعد_البدء` datetime NOT NULL,
  `موعد_الانتهاء` datetime DEFAULT NULL COMMENT 'الوقت اللي الخدمة خلصت فيه فعلاً',
  `حلاقين_كود` int NOT NULL,
  `عملاء_كود` int NOT NULL,
  `خصم_كود` int DEFAULT NULL COMMENT 'العرض اللي اتطبّق',
  `مبلغ_الخصم` decimal(10,2) NOT NULL DEFAULT '0.00',
  `المدفوع` decimal(10,2) NOT NULL DEFAULT '0.00',
  `طريقة_الدفع` enum('فيزا','انستاباي','محفظة إلكترونية') DEFAULT NULL COMMENT 'فاضي = لسه ما دفعش',
  `ملاحظات` varchar(255) DEFAULT NULL,
  `تاريخ_التسجيل` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`كود`),
  KEY `idx_الزيارات_عملاء` (`عملاء_كود`),
  KEY `fk_الزيارات_خصم` (`خصم_كود`),
  KEY `idx_الزيارات_موعد` (`موعد_البدء`),
  KEY `idx_الزيارات_حلاق_موعد` (`حلاقين_كود`,`موعد_البدء`),
  CONSTRAINT `fk_الزيارات_حلاقين` FOREIGN KEY (`حلاقين_كود`) REFERENCES `حلاقين` (`كود`),
  CONSTRAINT `fk_الزيارات_خصم` FOREIGN KEY (`خصم_كود`) REFERENCES `الخصم` (`كود`),
  CONSTRAINT `fk_الزيارات_عملاء` FOREIGN KEY (`عملاء_كود`) REFERENCES `عملاء` (`كود`),
  CONSTRAINT `الزيارات_chk_1` CHECK (((`موعد_الانتهاء` is null) or (`موعد_الانتهاء` > `موعد_البدء`))),
  CONSTRAINT `الزيارات_chk_2` CHECK ((`مبلغ_الخصم` >= 0)),
  CONSTRAINT `الزيارات_chk_3` CHECK ((`المدفوع` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `بنود_الزيارة` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `زيارات_كود` int NOT NULL,
  `خدمات_كود` int NOT NULL,
  `السعر` decimal(10,2) NOT NULL COMMENT 'لو سبته فاضي بيتنسخ من الخدمات',
  `المدة` int NOT NULL COMMENT 'بالدقايق، لو سبتها فاضية بتتنسخ من الخدمات',
  PRIMARY KEY (`كود`),
  UNIQUE KEY `uq_بنود_زيارة_خدمة` (`زيارات_كود`,`خدمات_كود`),
  KEY `fk_بنود_خدمات` (`خدمات_كود`),
  CONSTRAINT `fk_بنود_خدمات` FOREIGN KEY (`خدمات_كود`) REFERENCES `الخدمات` (`كود`),
  CONSTRAINT `fk_بنود_زيارات` FOREIGN KEY (`زيارات_كود`) REFERENCES `الزيارات` (`كود`) ON DELETE CASCADE,
  CONSTRAINT `بنود_الزيارة_chk_1` CHECK ((`السعر` >= 0)),
  CONSTRAINT `بنود_الزيارة_chk_2` CHECK ((`المدة` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `تقييم` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `زيارات_كود` int NOT NULL,
  `كومنت` text,
  `الدرجة` int NOT NULL COMMENT 'من 1 لـ 10',
  `تاريخ_التسجيل` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`كود`),
  UNIQUE KEY `uq_تقييم_زيارة` (`زيارات_كود`),
  CONSTRAINT `fk_تقييم_زيارات` FOREIGN KEY (`زيارات_كود`) REFERENCES `الزيارات` (`كود`) ON DELETE CASCADE,
  CONSTRAINT `تقييم_chk_1` CHECK ((`الدرجة` between 1 and 10))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `تغييرات_الحجز` (
  `كود` int NOT NULL AUTO_INCREMENT,
  `زيارات_كود` int NOT NULL,
  `نوع_التغيير` enum('حلاق','ميعاد','حلاق وميعاد','إلغاء') NOT NULL,
  `الحلاق_القديم` int NOT NULL,
  `الحلاق_الجديد` int NOT NULL,
  `الميعاد_القديم` datetime NOT NULL,
  `الميعاد_الجديد` datetime NOT NULL,
  `اتبلغ` tinyint(1) NOT NULL DEFAULT '0' COMMENT '1 = الكاشير كلّم العميل',
  `تاريخ_التغيير` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`كود`),
  KEY `idx_تغييرات_اتبلغ` (`اتبلغ`),
  KEY `fk_تغييرات_الزيارات` (`زيارات_كود`),
  KEY `fk_تغييرات_الحلاق_القديم` (`الحلاق_القديم`),
  KEY `fk_تغييرات_الحلاق_الجديد` (`الحلاق_الجديد`),
  CONSTRAINT `fk_تغييرات_الحلاق_الجديد` FOREIGN KEY (`الحلاق_الجديد`) REFERENCES `حلاقين` (`كود`),
  CONSTRAINT `fk_تغييرات_الحلاق_القديم` FOREIGN KEY (`الحلاق_القديم`) REFERENCES `حلاقين` (`كود`),
  CONSTRAINT `fk_تغييرات_الزيارات` FOREIGN KEY (`زيارات_كود`) REFERENCES `الزيارات` (`كود`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- الـ Views (الحسابات اللي بتتغير كل يوم زي السن والعمولة)
-- ---------------------------------------------------------------------
CREATE VIEW `الزيارات_بالحساب` AS
SELECT z.*, h.`اسم` AS `الحلاق`, c.`اسم` AS `العميل`, c.`هاتف` AS `هاتف_العميل`,
       COALESCE(b.`الإجمالي`, 0) AS `الإجمالي`,
       COALESCE(b.`الإجمالي`, 0) - z.`مبلغ_الخصم` AS `الصافي`,
       z.`موعد_البدء` + INTERVAL COALESCE(b.`المدة`, 0) MINUTE AS `الانتهاء_المتوقع`
FROM `الزيارات` z
JOIN `حلاقين` h ON h.`كود` = z.`حلاقين_كود`
JOIN `عملاء` c ON c.`كود` = z.`عملاء_كود`
LEFT JOIN (SELECT `زيارات_كود`, SUM(`السعر`) AS `الإجمالي`, SUM(`المدة`) AS `المدة`
           FROM `بنود_الزيارة` GROUP BY `زيارات_كود`) b ON b.`زيارات_كود` = z.`كود`;

CREATE VIEW `حلاقين_بالعمر` AS
SELECT h.*,
       TIMESTAMPDIFF(YEAR, h.`تاريخ_الميلاد`, CURDATE()) AS `العمر`,
       TIMESTAMPDIFF(YEAR, h.`تاريخ_التعيين`, CURDATE()) AS `سنين_في_المحل`,
       h.`خبرة_قبل_التعيين` + TIMESTAMPDIFF(YEAR, h.`تاريخ_التعيين`, CURDATE()) AS `الخبرة_كلها`
FROM `حلاقين` h;

CREATE VIEW `حساب_الحلاقين_الشهري` AS
SELECT h.`كود` AS `حلاقين_كود`, h.`اسم` AS `الحلاق`,
       DATE_FORMAT(v.`موعد_البدء`, '%Y-%m') AS `الشهر`,
       COUNT(*) AS `عدد_الزيارات`,
       SUM(v.`الصافي`) AS `الدخل`,
       h.`نسبة_العمولة`,
       ROUND(SUM(v.`الصافي`) * h.`نسبة_العمولة` / 100, 2) AS `العمولة`,
       h.`المرتب`,
       h.`المرتب` + ROUND(SUM(v.`الصافي`) * h.`نسبة_العمولة` / 100, 2) AS `المستحق`
FROM `الزيارات_بالحساب` v
JOIN `حلاقين` h ON h.`كود` = v.`حلاقين_كود`
WHERE v.`الحالة` = 'خلص'
GROUP BY h.`كود`, DATE_FORMAT(v.`موعد_البدء`, '%Y-%m');

CREATE VIEW `حجوزات_محتاجة_تبليغ` AS
SELECT t.`كود`, t.`زيارات_كود`, t.`نوع_التغيير`,
       c.`اسم` AS `العميل`, c.`هاتف` AS `هاتف_العميل`,
       hq.`اسم` AS `الحلاق_القديم`, t.`الميعاد_القديم`,
       hg.`اسم` AS `الحلاق_الجديد`, t.`الميعاد_الجديد`,
       t.`تاريخ_التغيير`
FROM `تغييرات_الحجز` t
JOIN `الزيارات` z ON z.`كود` = t.`زيارات_كود`
JOIN `عملاء` c   ON c.`كود` = z.`عملاء_كود`
JOIN `حلاقين` hq ON hq.`كود` = t.`الحلاق_القديم`
JOIN `حلاقين` hg ON hg.`كود` = t.`الحلاق_الجديد`
WHERE t.`اتبلغ` = 0;

-- ---------------------------------------------------------------------
-- الـ Triggers (الحماية: بترفض أي حجز غلط قبل ما يتسجل)
-- ---------------------------------------------------------------------
DELIMITER $$

CREATE TRIGGER `منع_الحجز_مع_حلاق_موقف` BEFORE INSERT ON `الزيارات` FOR EACH ROW
BEGIN
  IF (SELECT `نشط` FROM `حلاقين` WHERE `كود` = NEW.`حلاقين_كود`) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'الحلاق ده موقّف، احجز مع حلاق تاني';
  END IF;
END$$

CREATE TRIGGER `منع_الحجز_المتكرر` BEFORE INSERT ON `الزيارات` FOR EACH ROW
BEGIN
  IF EXISTS (
      SELECT 1 FROM `الزيارات_بالحساب` v
      WHERE v.`حلاقين_كود` = NEW.`حلاقين_كود`                 
        AND v.`الحالة` IN ('محجوز', 'جاري')                    
        AND NEW.`موعد_البدء` >= v.`موعد_البدء`                 
        AND NEW.`موعد_البدء` < GREATEST(v.`الانتهاء_المتوقع`,  
                                        v.`موعد_البدء` + INTERVAL 1 MINUTE)
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'الحلاق ده عنده حجز في الوقت ده';
  END IF;
END$$

CREATE TRIGGER `منع_النقل_لحلاق_موقف` BEFORE UPDATE ON `الزيارات` FOR EACH ROW
BEGIN
  IF NEW.`الحالة` IN ('محجوز', 'جاري')
     AND (NEW.`حلاقين_كود` <> OLD.`حلاقين_كود` OR OLD.`الحالة` NOT IN ('محجوز', 'جاري'))
     AND (SELECT `نشط` FROM `حلاقين` WHERE `كود` = NEW.`حلاقين_كود`) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'الحلاق ده موقّف، انقل الحجز لحلاق تاني';
  END IF;
END$$

CREATE TRIGGER `منع_تداخل_تعديل_الموعد` BEFORE UPDATE ON `الزيارات` FOR EACH ROW
BEGIN
  DECLARE `م_المدة` INT;
  DECLARE `م_النهاية` DATETIME;

  IF NEW.`الحالة` IN ('محجوز', 'جاري')
     AND (NEW.`موعد_البدء` <> OLD.`موعد_البدء`
          OR NEW.`حلاقين_كود` <> OLD.`حلاقين_كود`
          OR OLD.`الحالة` NOT IN ('محجوز', 'جاري')) THEN

    SET `م_المدة` = (SELECT COALESCE(SUM(`المدة`), 0) FROM `بنود_الزيارة` WHERE `زيارات_كود` = NEW.`كود`);
    SET `م_النهاية` = NEW.`موعد_البدء` + INTERVAL GREATEST(`م_المدة`, 1) MINUTE;

    IF EXISTS (
        SELECT 1 FROM `الزيارات_بالحساب` w
        WHERE w.`حلاقين_كود` = NEW.`حلاقين_كود`
          AND w.`كود` <> NEW.`كود`
          AND w.`الحالة` IN ('محجوز', 'جاري')
          AND w.`موعد_البدء` < `م_النهاية`
          AND GREATEST(w.`الانتهاء_المتوقع`, w.`موعد_البدء` + INTERVAL 1 MINUTE) > NEW.`موعد_البدء`
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'الميعاد الجديد بيدخل في حجز تاني لنفس الحلاق';
    END IF;
  END IF;
END$$

CREATE TRIGGER `سجل_تغيير_الحجز` AFTER UPDATE ON `الزيارات` FOR EACH ROW
BEGIN
  DECLARE `م_النوع` VARCHAR(20) DEFAULT NULL;

  IF OLD.`الحالة` = 'محجوز' THEN
    IF NEW.`الحالة` = 'اتلغى' THEN
      SET `م_النوع` = 'إلغاء';
    ELSEIF NEW.`الحالة` IN ('محجوز', 'جاري') THEN
      IF NEW.`حلاقين_كود` <> OLD.`حلاقين_كود` AND NEW.`موعد_البدء` <> OLD.`موعد_البدء` THEN
        SET `م_النوع` = 'حلاق وميعاد';
      ELSEIF NEW.`حلاقين_كود` <> OLD.`حلاقين_كود` THEN
        SET `م_النوع` = 'حلاق';
      ELSEIF NEW.`موعد_البدء` <> OLD.`موعد_البدء` THEN
        SET `م_النوع` = 'ميعاد';
      END IF;
    END IF;
  END IF;

  IF `م_النوع` IS NOT NULL THEN
    INSERT INTO `تغييرات_الحجز`
      (`زيارات_كود`, `نوع_التغيير`, `الحلاق_القديم`, `الحلاق_الجديد`, `الميعاد_القديم`, `الميعاد_الجديد`)
    VALUES
      (NEW.`كود`, `م_النوع`, OLD.`حلاقين_كود`, NEW.`حلاقين_كود`, OLD.`موعد_البدء`, NEW.`موعد_البدء`);
  END IF;
END$$

CREATE TRIGGER `انسخ_سعر_الخدمة` BEFORE INSERT ON `بنود_الزيارة` FOR EACH ROW
BEGIN
  SET NEW.`السعر` = IFNULL(NEW.`السعر`, (SELECT `السعر` FROM `الخدمات` WHERE `كود` = NEW.`خدمات_كود`)),
      NEW.`المدة` = IFNULL(NEW.`المدة`, (SELECT `مدة_الخدمة` FROM `الخدمات` WHERE `كود` = NEW.`خدمات_كود`));
END$$

CREATE TRIGGER `منع_تداخل_الخدمات` BEFORE INSERT ON `بنود_الزيارة` FOR EACH ROW
BEGIN
  DECLARE `م_الحلاق` INT;
  DECLARE `م_البداية` DATETIME;
  DECLARE `م_النهاية` DATETIME;

  
  SET `م_الحلاق`  = (SELECT `حلاقين_كود` FROM `الزيارات_بالحساب`
                   WHERE `كود` = NEW.`زيارات_كود` AND `الحالة` IN ('محجوز', 'جاري'));
  SET `م_البداية` = (SELECT `موعد_البدء` FROM `الزيارات_بالحساب` WHERE `كود` = NEW.`زيارات_كود`);
  SET `م_النهاية` = (SELECT `الانتهاء_المتوقع` + INTERVAL NEW.`المدة` MINUTE
                   FROM `الزيارات_بالحساب` WHERE `كود` = NEW.`زيارات_كود`);

  IF `م_الحلاق` IS NOT NULL AND EXISTS (
      SELECT 1 FROM `الزيارات_بالحساب` w
      WHERE w.`حلاقين_كود` = `م_الحلاق`
        AND w.`كود` <> NEW.`زيارات_كود`                         
        AND w.`الحالة` IN ('محجوز', 'جاري')
        AND w.`موعد_البدء` < `م_النهاية`                           
        AND GREATEST(w.`الانتهاء_المتوقع`, w.`موعد_البدء` + INTERVAL 1 MINUTE) > `م_البداية`  
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'الخدمة دي هتخلي الحجز يدخل في حجز تاني لنفس الحلاق';
  END IF;
END$$

CREATE TRIGGER `منع_ايقاف_حلاق_عنده_حجوزات` BEFORE UPDATE ON `حلاقين` FOR EACH ROW
BEGIN
  DECLARE `م_العدد` INT;
  DECLARE `م_الرسالة` VARCHAR(200);

  IF OLD.`نشط` = 1 AND NEW.`نشط` = 0 THEN
    SET `م_العدد` = (SELECT COUNT(*) FROM `الزيارات`
                     WHERE `حلاقين_كود` = OLD.`كود`
                       AND `الحالة` IN ('محجوز', 'جاري')
                       AND `موعد_البدء` >= CURDATE());
    IF `م_العدد` > 0 THEN
      SET `م_الرسالة` = CONCAT('الحلاق ده عنده ', `م_العدد`,
                               ' حجز جاي. انقلهم لحلاق تاني أو الغيهم الأول');
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = `م_الرسالة`;
    END IF;
  END IF;
END$$

DELIMITER ;
