USE hotel_montanita;
GO

IF COL_LENGTH(N'dbo.reservas', N'checkin_en') IS NULL
BEGIN
    ALTER TABLE dbo.reservas ADD checkin_en datetime2(0) NULL;
END;
GO
