USE CoffeeChainDb;
GO

IF COL_LENGTH(N'dbo.Products', N'IsActivate') IS NULL
BEGIN
    ALTER TABLE dbo.Products
        ADD IsActivate BIT NOT NULL CONSTRAINT DF_Products_IsActivate DEFAULT (1) WITH VALUES;
END;
GO
