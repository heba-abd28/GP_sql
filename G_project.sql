CREATE DATABASE EventoDB;
USE EventoDB;

    
/*============USERS============= */

CREATE TABLE Users (
    UserId INT PRIMARY KEY IDENTITY(1,1),
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) UNIQUE NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    Role NVARCHAR(20) NOT NULL CHECK (Role IN ('Company', 'Supplier', 'Admin')),
    CreatedAt DATETIME DEFAULT GETDATE()
);

/*============COMPANIES============= */

CREATE TABLE Companies (
    CompanyId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT UNIQUE NOT NULL,
    CompanyName NVARCHAR(150) NOT NULL,

    FOREIGN KEY (UserId) REFERENCES Users(UserId)
);

/*============SUPPLIERS============= */
CREATE TABLE Suppliers (
    SupplierId INT PRIMARY KEY IDENTITY(1,1),
    UserId INT UNIQUE NOT NULL,
    BusinessName NVARCHAR(150) NOT NULL,
    Category NVARCHAR(100),
    Location NVARCHAR(150),
    Description NVARCHAR(MAX),
    Email NVARCHAR(150),
    Phone NVARCHAR(50),
    Capacity NVARCHAR(100),
    CoverImageUrl NVARCHAR(255),
    Status NVARCHAR(50) DEFAULT 'Pending',

    FOREIGN KEY (UserId) REFERENCES Users(UserId)
);

/*============SERVICES============= */

CREATE TABLE Services (
    ServiceId INT PRIMARY KEY IDENTITY(1,1),
    ServiceName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(MAX)
);
/*============SUPPLIER SERVICES============= */

CREATE TABLE SupplierServices (
    SupplierServiceId INT PRIMARY KEY IDENTITY(1,1),
    SupplierId INT NOT NULL,
    ServiceId INT NOT NULL,
    PriceFrom DECIMAL(10,2),
    PriceTo DECIMAL(10,2),
    IsAvailable BIT DEFAULT 1,

    FOREIGN KEY (SupplierId) REFERENCES Suppliers(SupplierId),
    FOREIGN KEY (ServiceId) REFERENCES Services(ServiceId)
);
/*============PACKAGES============= */
CREATE TABLE Packages (
    PackageId INT PRIMARY KEY IDENTITY(1,1),
    CreatedByAdminId INT NOT NULL,
    PackageName NVARCHAR(150) NOT NULL,
    Tier NVARCHAR(50),
    Description NVARCHAR(MAX),
    Location NVARCHAR(150),
    Duration NVARCHAR(100),
    Capacity INT,
    TotalPrice DECIMAL(10,2) NOT NULL,
    PricePerPerson DECIMAL(10,2),
    PlatformFee DECIMAL(10,2),
    Status NVARCHAR(50) DEFAULT 'Draft',
    IsFeatured BIT DEFAULT 0,
    IsVisibleToCompanies BIT DEFAULT 1,
    CreatedAt DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (CreatedByAdminId) REFERENCES Users(UserId)
);

/*============PACKAGE SUPPLIER SERVICES============= */
CREATE TABLE PackageSupplierServices (
    PackageId INT NOT NULL,
    SupplierServiceId INT NOT NULL,
    Cost DECIMAL(10,2) NOT NULL,

    PRIMARY KEY (PackageId, SupplierServiceId),

    FOREIGN KEY (PackageId) REFERENCES Packages(PackageId),
    FOREIGN KEY (SupplierServiceId) REFERENCES SupplierServices(SupplierServiceId)
);

/*============PACKAGE IMAGES============= */

CREATE TABLE PackageImages (
    ImageId INT PRIMARY KEY IDENTITY(1,1),
    PackageId INT NOT NULL,
    ImageUrl NVARCHAR(255) NOT NULL,
    ImageType NVARCHAR(50),

    FOREIGN KEY (PackageId) REFERENCES Packages(PackageId)
);
/*============EVENT REQUESTS============= */
CREATE TABLE EventRequests (
    RequestId INT PRIMARY KEY IDENTITY(1,1),
    CompanyId INT NOT NULL,
    EventType NVARCHAR(100) NOT NULL,
    Attendees INT,
    EventTime NVARCHAR(50),
    LocationPreference NVARCHAR(150),
    Setting NVARCHAR(50),
    TotalBudget DECIMAL(10,2),
    BudgetPerPerson DECIMAL(10,2),
    FoodType NVARCHAR(100),
    ActivityType NVARCHAR(100),
    VenueStyle NVARCHAR(100),
    TransportationNeeded BIT,
    Notes NVARCHAR(MAX),
    RequestStatus NVARCHAR(50) DEFAULT 'Pending',
    CreatedAt DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (CompanyId) REFERENCES Companies(CompanyId)
);

/*============ EVENT REQUEST DATES============= */

CREATE TABLE EventRequestDates (
    RequestDateId INT PRIMARY KEY IDENTITY(1,1),
    RequestId INT NOT NULL,
    PreferredDate DATE NOT NULL,

    FOREIGN KEY (RequestId) REFERENCES EventRequests(RequestId)
);
/*============ EVENT REQUEST PACKAGES============= */
CREATE TABLE EventRequestPackages (
    RequestId INT NOT NULL,
    PackageId INT NOT NULL,
    MatchScore INT,
    MatchLabel NVARCHAR(50),

    PRIMARY KEY (RequestId, PackageId),

    FOREIGN KEY (RequestId) REFERENCES EventRequests(RequestId),
    FOREIGN KEY (PackageId) REFERENCES Packages(PackageId)
);
/*============BOOKINGS============= */
CREATE TABLE Bookings (
    BookingId INT PRIMARY KEY IDENTITY(1,1),

    RequestId INT UNIQUE NOT NULL,

    PackageId INT NOT NULL,

    BookingDate DATE,

    TotalPrice DECIMAL(10,2),

    CommissionAmount DECIMAL(10,2),

    SpecialRequests NVARCHAR(MAX),

    Status NVARCHAR(50) DEFAULT 'Pending',

    CreatedAt DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (RequestId) REFERENCES EventRequests(RequestId),

    FOREIGN KEY (PackageId) REFERENCES Packages(PackageId)
);

/*============REVIEWS============= */
CREATE TABLE Reviews (
    ReviewId INT PRIMARY KEY IDENTITY(1,1),
    BookingId INT NOT NULL,
    CompanyId INT NOT NULL,
    PackageId INT NOT NULL,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    ReviewCategory NVARCHAR(50),
    Comment NVARCHAR(MAX),
    CreatedAt DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (BookingId) REFERENCES Bookings(BookingId),
    FOREIGN KEY (CompanyId) REFERENCES Companies(CompanyId),
    FOREIGN KEY (PackageId) REFERENCES Packages(PackageId)
);

/*============SUPPLIER AVAILABILITY============= */

CREATE TABLE SupplierAvailability (
    AvailabilityId INT PRIMARY KEY IDENTITY(1,1),
    SupplierId INT NOT NULL,
    AvailableDate DATE NOT NULL,
    IsAvailable BIT DEFAULT 1,
    AvailabilityStatus NVARCHAR(50) DEFAULT 'Available',

    FOREIGN KEY (SupplierId) REFERENCES Suppliers(SupplierId)
);
/*============CONTACT MESSAGES============ */

CREATE TABLE ContactMessages (
    MessageId INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL,
    Company NVARCHAR(150),
    Message NVARCHAR(MAX) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

/*============INSERT USERS============ */


INSERT INTO Users (FullName, Email, PasswordHash, Role)
VALUES
('Evento Admin', 'admin@evento.jo', 'hashed_admin_123', 'Admin'),
('Lina Haddad', 'lina@aramex.com', 'hashed_company_123', 'Company'),
('Omar Khaled', 'omar@zain.com', 'hashed_company_456', 'Company'),
('Sky Lounge Team', 'bookings@skylounge.jo', 'hashed_supplier_123', 'Supplier'),
('Levant Catering', 'sales@levantcatering.jo', 'hashed_supplier_456', 'Supplier'),
('Jordan Live Band', 'hello@jordanliveband.jo', 'hashed_supplier_789', 'Supplier');


/*============INSERT COMPANIES============ */
INSERT INTO Companies (UserId, CompanyName)
VALUES
(2, 'Aramex'),
(3, 'Zain Jordan');

/*============ INSERT SUPPLIERS============ */

INSERT INTO Suppliers
(UserId, BusinessName, Category, Location, Description, Email, Phone, Capacity, CoverImageUrl, Status)
VALUES
(4, 'Sky Lounge Amman', 'Venue', 'Abdali, Amman',
'Modern rooftop venue suitable for corporate events.',
'bookings@skylounge.jo', '+962 6 555 1212',
'Up to 120 guests',
'/images/rooftop.jpg',
'Approved'),

(5, 'Levant Catering Co.', 'Catering', 'Amman',
'Corporate catering supplier for business events.',
'sales@levantcatering.jo', '+962 7 9000 2222',
'Up to 300 guests',
'/images/catering.jpg',
'Approved'),

(6, 'Jordan Live Band', 'Activities', 'Amman',
'Entertainment and music provider for corporate events.',
'hello@jordanliveband.jo', '+962 7 8888 3333',
'Indoor and outdoor events',
'/images/activity.jpg',
'Approved');

/*============ INSERT SERVICES============ */
INSERT INTO Services (ServiceName, Description)
VALUES
('Venue', 'Event venues and halls'),
('Catering', 'Food and beverage services'),
('Activities', 'Entertainment and team activities'),
('AV & Lighting', 'Audio and lighting setup'),
('Photography', 'Photography coverage'),
('Transport', 'Transportation services');

/*============ INSERT SUPPLIER SERVICES=========== */

INSERT INTO SupplierServices
(SupplierId, ServiceId, PriceFrom, PriceTo, IsAvailable)
VALUES
(1, 1, 1500, 2500, 1),
(2, 2, 900, 1800, 1),
(3, 3, 600, 1200, 1);
/*============ INSERT PACKAGES=========== */
INSERT INTO Packages
(CreatedByAdminId, PackageName, Tier, Description, Location, Duration, Capacity, TotalPrice, PricePerPerson, PlatformFee, Status, IsFeatured, IsVisibleToCompanies)
VALUES
(1, 'Rooftop Connect Package', 'Standard',
'Corporate networking package with venue, catering, and activities.',
'Abdali, Amman',
'4 hours',
80,
4200,
52.5,
400,
'Published',
1,
1),

(1, 'Quarterly All-Hands Package', 'Business',
'Complete package for company meetings and presentations.',
'Amman',
'5 hours',
120,
5200,
43.33,
500,
'Published',
1,
1),

(1, 'Strategy Offsite Package', 'Premium',
'Premium leadership offsite package.',
'Dead Sea',
'1 day',
50,
6800,
136,
650,
'Published',
0,
1);

/*============ PACKAGE SUPPLIER SERVICES=========== */

INSERT INTO PackageSupplierServices
(PackageId, SupplierServiceId, Cost)
VALUES
(1, 1, 1800),
(1, 2, 1500),
(1, 3, 500),

(2, 1, 2200),
(2, 2, 2000),

(3, 1, 2500),
(3, 2, 2300),
(3, 3, 1350);

/*============ INSERT PACKAGE IMAGES=========== */

INSERT INTO PackageImages
(PackageId, ImageUrl, ImageType)
VALUES
(1, '/images/rooftop.jpg', 'Main'),
(1, '/images/catering.jpg', 'Catering'),
(1, '/images/activity.jpg', 'Activity'),

(2, '/images/ballroom.jpg', 'Main'),
(2, '/images/buffet.jpg', 'Catering'),
(2, '/images/training.jpg', 'Activity'),

(3, '/images/workshop.jpg', 'Main'),
(3, '/images/training.jpg', 'Activity'),
(3, '/images/buffet.jpg', 'Catering');

/*============ INSERT EVENT REQUESTS=========== */
INSERT INTO EventRequests
(CompanyId, EventType, Attendees, EventTime, LocationPreference, Setting, TotalBudget, BudgetPerPerson, FoodType, ActivityType, VenueStyle, TransportationNeeded, Notes, RequestStatus)
VALUES
(1, 'Team Building', 50, '10:00 AM', 'Amman', 'Indoor',
3500, 70,
'Mediterranean',
'Outdoor team challenge',
'Modern rooftop',
1,
'Need casual networking space.',
'Pending'),

(2, 'Company Dinner', 80, '7:00 PM', 'Amman', 'Indoor',
5000, 62.5,
'Buffet',
'Live music',
'Elegant hall',
0,
'Need projector and sound system.',
'Confirmed');

/*============ INSERT EVENT REQUEST DATES=========== */

INSERT INTO EventRequestDates
(RequestId, PreferredDate)
VALUES
(1, '2026-06-10'),
(1, '2026-06-12'),
(1, '2026-06-15'),

(2, '2026-06-20'),
(2, '2026-06-22');
/*============INSERT EVENT REQUEST PACKAGES=========== */

INSERT INTO EventRequestPackages
(RequestId, PackageId, MatchScore, MatchLabel)
VALUES
(1, 1, 92, 'Best Match'),
(1, 2, 78, 'Good Value'),

(2, 2, 95, 'Best Match'),
(2, 3, 70, 'Premium Option');

/*============INSERT BOOKINGS=========== */
INSERT INTO Bookings
(RequestId, PackageId, BookingDate, TotalPrice, CommissionAmount, SpecialRequests, Status)
VALUES
(2, 2, '2026-06-20',
5200,
520,
'Please prepare projector and microphones.',
'Confirmed'),

(1, 1, NULL,
4200,
420,
'Waiting for final confirmation.',
'Pending');
/*============INSERT REVIEWS=========== */

INSERT INTO Reviews
(BookingId, CompanyId, PackageId, Rating, ReviewCategory, Comment)
VALUES
(1, 2, 2, 5, 'Overall',
'Excellent organization and smooth experience.'),

(1, 2, 2, 4, 'Catering',
'Food quality was very good and professional.');

/*============ INSERT SUPPLIER AVAILABILITY=========== */
INSERT INTO SupplierAvailability
(SupplierId, AvailableDate, IsAvailable, AvailabilityStatus)
VALUES
(1, '2026-06-10', 1, 'Available'),
(1, '2026-06-12', 1, 'Available'),
(1, '2026-06-20', 0, 'Booked'),

(2, '2026-06-10', 1, 'Available'),
(2, '2026-06-20', 0, 'Booked'),

(3, '2026-06-12', 1, 'Available'),
(3, '2026-06-22', 1, 'Available');
/*============ INSERT CONTACT MESSAGES=========== */
INSERT INTO ContactMessages
(Name, Email, Company, Message)
VALUES
('Sara Ahmad', 'sara@startup.jo', 'Startup JO',
'I would like to ask about workshop packages.'),

('Nour Ali', 'nour@supplier.jo', 'Nour Events',
'I want to join Evento as a supplier.');





