use [AWS-Chennai-UG] 
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'ThisIsNotMyStrongPassword#';


use [AWS-Chennai-UG] 
CREATE CERTIFICATE [column-level-encryption-cert] WITH SUBJECT = 'This certificate is for column level encryption';

use [AWS-Chennai-UG]
CREATE SYMMETRIC KEY [AWS-Chennai-UG-symmetric-key]
WITH ALGORITHM = AES_256
ENCRYPTION BY CERTIFICATE [column-level-encryption-cert];
GO

CREATE TABLE CustomerInfo
(CustID        INT PRIMARY KEY, 
 CustName     VARCHAR(50) NOT NULL, 
 AccountNumber VARCHAR(10) NOT NULL
)


Insert into CustomerInfo (CustID,CustName,AccountNumber)
Select 1,'User1',11111111 UNION ALL
Select 2, 'User2',22222222 UNION ALL
Select 3, 'User3',33333333 UNION ALL
Select 4,'User4',44444444 UNION ALL
Select 5, '5',55555555

use [AWS-Chennai-UG]
ALTER TABLE CustomerInfo
ADD AccountNumber_encrypt varbinary(MAX)

select * from CustomerInfo

use [AWS-Chennai-UG]
OPEN SYMMETRIC KEY [AWS-Chennai-UG-symmetric-key]
DECRYPTION BY CERTIFICATE [column-level-encryption-cert];
UPDATE CustomerInfo
SET AccountNumber_encrypt = EncryptByKey (Key_GUID('AWS-Chennai-UG-symmetric-key'), AccountNumber)
FROM CustomerInfo;
GO

ALTER TABLE CustomerInfo DROP COLUMN AccountNumber;
GO

select * from CustomerInfo


--To view the encrypted data
OPEN SYMMETRIC KEY [AWS-Chennai-UG-symmetric-key]
DECRYPTION BY CERTIFICATE [column-level-encryption-cert];
SELECT CustID, CustName,AccountNumber_encrypt AS 'Encrypted data',
CONVERT(varchar, DecryptByKey(AccountNumber_encrypt)) AS 'Decrypted Bank account number'
FROM CustomerInfo;