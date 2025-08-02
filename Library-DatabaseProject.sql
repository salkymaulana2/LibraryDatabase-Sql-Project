-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 18, 2024 at 01:44 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `uaspbd`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `InsertPeminjaman` (IN `p_kd_pinjam` CHAR(10), IN `p_kd_mahasiswa` CHAR(3), IN `p_kd_buku` CHAR(10), IN `p_kd_admin` CHAR(10), IN `p_tgl_pinjam` DATETIME)   BEGIN
    INSERT INTO `peminjaman` (
        `kd_pinjam`, `kd_mahasiswa`, `kd_buku`, `kd_admin`, `tgl_pinjam`
    ) VALUES (
        p_kd_pinjam, p_kd_mahasiswa, p_kd_buku, p_kd_admin, p_tgl_pinjam
    );
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kembalikan_buku` (IN `p_kd_peminjaman` CHAR(10), IN `p_tgl_kembali` DATE)   BEGIN
    DECLARE v_denda INT DEFAULT 0;
    DECLARE v_batas_waktu DATE;
    DECLARE v_status VARCHAR(20);

    -- Ambil batas waktu dari tabel peminjaman
    SELECT batas_waktu INTO v_batas_waktu 
    FROM peminjaman 
    WHERE kd_peminjaman = p_kd_peminjaman;

    -- Tentukan status dan hitung denda jika tanggal kembali melebihi batas waktu
    IF p_tgl_kembali > v_batas_waktu THEN
        SET v_status = 'Terlambat';
        SET v_denda = DATEDIFF(p_tgl_kembali, v_batas_waktu) * 1000;
    ELSE
        SET v_status = 'Selesai';
    END IF;

    -- Update tabel peminjaman dengan tanggal kembali, status, dan denda
    UPDATE peminjaman
    SET tgl_kembali = p_tgl_kembali, 
        status = v_status, 
        denda = v_denda
    WHERE kd_peminjaman = p_kd_peminjaman;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_tambah_buku` (IN `p_kd_buku` CHAR(10), IN `p_kd_judul` CHAR(10))   BEGIN
    -- Insert a new book record into the buku table
    INSERT INTO buku (
        kd_buku, kd_judul
    ) VALUES (
        p_kd_buku, p_kd_judul
    );
END$$

--
-- Functions
--
CREATE DEFINER=`root`@`localhost` FUNCTION `BukuSeringDipinjam` () RETURNS CHAR(10) CHARSET utf8mb4 COLLATE utf8mb4_general_ci  BEGIN
    DECLARE buku_tersering CHAR(10);
    
    SELECT kd_buku
    INTO buku_tersering
    FROM peminjaman
    GROUP BY kd_buku
    ORDER BY COUNT(*) DESC
    LIMIT 1;
    
    RETURN buku_tersering;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_cek_status_peminjaman` (`kd_pinjam` INT) RETURNS VARCHAR(20) CHARSET utf8mb4 COLLATE utf8mb4_general_ci  BEGIN
    DECLARE status VARCHAR(20);
    
    SELECT 
        CASE 
            WHEN COUNT(*) > 0 THEN 'Dipinjam'
            ELSE 'Belum Dipinjam'
        END INTO status
    FROM 
        peminjaman
    WHERE 
        kd_pinjam = kd_pinjam;
    
    RETURN status;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `HitungDenda` (`pTgl_kembali` DATETIME, `pBatas_waktu` DATETIME) RETURNS INT(11)  BEGIN
    DECLARE vDenda INT;
    
    IF pTgl_kembali > pBatas_waktu THEN
        SET vDenda = DATEDIFF(pTgl_kembali, pBatas_waktu) * 25000;
    ELSE
        SET vDenda = 0;
    END IF;
    
    RETURN vDenda;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `kd_admin` char(10) NOT NULL,
  `nama_admin` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(20) NOT NULL,
  `jenis_kelamin` enum('laki-laki','perempuan') NOT NULL,
  `no_hp` char(13) NOT NULL,
  `alamat` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`kd_admin`, `nama_admin`, `username`, `password`, `jenis_kelamin`, `no_hp`, `alamat`) VALUES
('A01', 'Aisyah', 'Aisyahica', 'Sehunganteng', 'perempuan', '081996191892', 'Sumbawa'),
('A02', 'Vita Suci Hidayah', 'Vita_suci', 'Vitacantik', 'perempuan', '081233826671', 'Gunung Kidul'),
('A03', 'Yasmin Kartika Iswari', 'Yasminkaar', 'Semaniscoklat', 'perempuan', '081328275346', 'Bantul');

-- --------------------------------------------------------

--
-- Table structure for table `buku`
--

CREATE TABLE `buku` (
  `kd_buku` char(10) NOT NULL,
  `kd_judul` char(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `buku`
--

INSERT INTO `buku` (`kd_buku`, `kd_judul`) VALUES
('B01', 'J01'),
('B02', 'J01'),
('B29', 'J01'),
('B03', 'J02'),
('B04', 'J02'),
('B30', 'J02'),
('B05', 'J03'),
('B06', 'J03'),
('B31', 'J03'),
('B07', 'J04'),
('B08', 'J04'),
('B32', 'J04'),
('B09', 'J05'),
('B10', 'J05'),
('B33', 'J05'),
('B11', 'J06'),
('B12', 'J06'),
('B34', 'J06'),
('B13', 'J07'),
('B14', 'J07'),
('B35', 'J07'),
('B15', 'J08'),
('B16', 'J08'),
('B36', 'J08'),
('B17', 'J09'),
('B19', 'J10'),
('B20', 'J10'),
('B21', 'J11'),
('B22', 'J11'),
('B23', 'J12'),
('B24', 'J12'),
('B25', 'J13'),
('B26', 'J13'),
('B27', 'J14'),
('B28', 'J14');

-- --------------------------------------------------------

--
-- Table structure for table `judul`
--

CREATE TABLE `judul` (
  `kd_judul` char(10) NOT NULL,
  `kategori_buku` varchar(20) NOT NULL,
  `judul_buku` varchar(255) NOT NULL,
  `tahun_terbit` char(4) NOT NULL,
  `penerbit` varchar(50) DEFAULT NULL,
  `pengarang` varchar(50) DEFAULT NULL,
  `stok` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `judul`
--

INSERT INTO `judul` (`kd_judul`, `kategori_buku`, `judul_buku`, `tahun_terbit`, `penerbit`, `pengarang`, `stok`) VALUES
('J01', 'Novel', 'Bumi', '2014', 'Gramedia', 'Tere Liye', 3),
('J02', 'Komik', 'One Piece', '1997', 'Shueisha', 'Eiichiro Oda', 3),
('J03', 'Ensiklopedia', 'Ensiklopedi Mini: Komputer', '2013', 'Angkasa', 'Irfan Ariffudin', 3),
('J04', 'Biografi', 'Biografi Soekarno', '2001', 'Bentang', 'Cindy Adams', 3),
('J05', 'Biografi', 'Biografi B.J. Habibie', '2010', 'Tiga Serangkai', 'Ainun Habibie', 3),
('J06', 'Biografi', 'Biografi Nelson Mandela', '1994', 'Little, Brown and Company', 'Nelson Mandela', 3),
('J07', 'Novel', 'Laskar Pelangi', '2005', 'Bentang Pustaka', 'Andrea Hirata', 3),
('J08', 'Novel', 'Ayat-Ayat Cinta', '2004', 'Republika', 'Habiburrahman El Shirazy', 3),
('J09', 'Novel', 'Harry Potter and the Philosopher\'s Stone', '1997', 'Bloomsbury', 'J.K. Rowling', 2),
('J10', 'Ensiklopedia', 'Ensiklopedia Umum', '2015', 'Gramedia', 'Tim Penulis', 2),
('J11', 'Ensiklopedia', 'Ensiklopedia Alam', '2012', 'Erlangga', 'David Attenborough', 2),
('J12', 'Komik', 'Doraemon', '1970', 'Shogakukan', 'Fujiko F. Fujio', 2),
('J13', 'Komik', 'Naruto', '1999', 'Shueisha', 'Masashi Kishimoto', 2),
('J14', 'Novel', 'Bulan', '2015', 'Gramedia', 'Tere Liye', 2);

-- --------------------------------------------------------

--
-- Table structure for table `mahasiswa`
--

CREATE TABLE `mahasiswa` (
  `kd_mahasiswa` char(3) NOT NULL,
  `nama_mahasiswa` varchar(100) NOT NULL,
  `nim` char(10) NOT NULL,
  `jenis_kelamin` enum('laki-laki','perempuan') NOT NULL,
  `jurusan` varchar(50) NOT NULL,
  `alamat` varchar(100) NOT NULL,
  `no_hp` char(13) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `mahasiswa`
--

INSERT INTO `mahasiswa` (`kd_mahasiswa`, `nama_mahasiswa`, `nim`, `jenis_kelamin`, `jurusan`, `alamat`, `no_hp`) VALUES
('M01', 'A Salky Maulana', '22.11.5321', 'laki-laki', 'Informatika', 'Makassar', '081327638900'),
('M02', 'Sukma Apri Ananda Putra', '22.11.5348', 'laki-laki', 'Informatika', 'Bandung', '0895363567821'),
('M03', 'Dio Mahendra', '22.11.5347', 'laki-laki', 'Informatika', 'Sumbawa', '081267548912'),
('M04', 'Aisyah Putri', '22.11.5349', 'perempuan', 'Informatika', 'Jakarta', '081245678912'),
('M05', 'Budi Santoso', '22.11.5350', 'laki-laki', 'Teknik Sipil', 'Surabaya', '081234567890'),
('M06', 'Citra Dewi', '22.11.5351', 'perempuan', 'Arsitektur', 'Yogyakarta', '081298765432'),
('M07', 'Dewi Sartika', '22.11.5352', 'perempuan', 'Desain Interior', 'Bali', '081223344556'),
('M08', 'Eko Prasetyo', '22.11.5353', 'laki-laki', 'Teknik Mesin', 'Semarang', '081212345678'),
('M09', 'Fajar Nugraha', '22.11.5354', 'laki-laki', 'Teknik Elektro', 'Bandung', '081223344567'),
('M10', 'Gita Ayu', '22.11.5355', 'perempuan', 'Teknik Kimia', 'Malang', '081234455667'),
('M11', 'Hendra Kurniawan', '22.11.5356', 'laki-laki', 'Manajemen', 'Palembang', '081245678901'),
('M12', 'Indah Permatasari', '22.11.5357', 'perempuan', 'Akuntansi', 'Padang', '081298765431'),
('M13', 'Joko Widodo', '22.11.5358', 'laki-laki', 'Hukum', 'Solo', '081223344568'),
('M14', 'Kartika Sari', '22.11.5359', 'perempuan', 'Ilmu Komunikasi', 'Mataram', '081223344569'),
('M15', 'Lukman Hakim', '22.11.5360', 'laki-laki', 'Kedokteran', 'Medan', '081234567891'),
('M16', 'Maya Anggraini', '22.11.5361', 'perempuan', 'Kedokteran Gigi', 'Denpasar', '081212345679'),
('M17', 'Nurul Fadhilah', '22.11.5362', 'perempuan', 'Keperawatan', 'Makassar', '081234556677'),
('M18', 'Oki Setiawan', '22.11.5363', 'laki-laki', 'Farmasi', 'Pontianak', '081223344570'),
('M19', 'Dahlia Poland', '22.11.5364', 'perempuan', 'Informatika', 'Lumajang', '081267548653'),
('M20', 'Rafael Mou', '22.11.5366', 'laki-laki', 'Informatika', 'Surabaya', '0895363567833'),
('M21', 'Haikal Ibrahim', '22.11.5370', 'laki-laki', 'Informatika', 'Morowali', '081327638902');

-- --------------------------------------------------------

--
-- Table structure for table `peminjaman`
--

CREATE TABLE `peminjaman` (
  `kd_pinjam` char(10) NOT NULL,
  `kd_mahasiswa` char(3) DEFAULT NULL,
  `kd_buku` char(10) DEFAULT NULL,
  `kd_admin` char(10) DEFAULT NULL,
  `tgl_pinjam` datetime DEFAULT current_timestamp(),
  `tgl_kembali` datetime DEFAULT NULL,
  `batas_waktu` datetime GENERATED ALWAYS AS (`tgl_pinjam` + interval 2 week) STORED,
  `status` varchar(50) GENERATED ALWAYS AS (case when `tgl_kembali` is null then 'Dipinjam' when `tgl_kembali` > `batas_waktu` then 'Terlambat' else 'Selesai' end) STORED,
  `denda` int(11) GENERATED ALWAYS AS (case when `tgl_kembali` > `batas_waktu` then (to_days(`tgl_kembali`) - to_days(`batas_waktu`)) * 25000 else 0 end) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `peminjaman`
--

INSERT INTO `peminjaman` (`kd_pinjam`, `kd_mahasiswa`, `kd_buku`, `kd_admin`, `tgl_pinjam`, `tgl_kembali`) VALUES
('P21', 'M02', 'B01', 'A02', '2024-05-14 00:00:00', NULL),
('P22', 'M02', 'B34', 'A02', '2024-05-14 00:00:00', NULL),
('P23', 'M03', 'B02', 'A01', '2024-05-16 00:00:00', NULL),
('P24', 'M03', 'B04', 'A01', '2024-05-16 00:00:00', NULL),
('P25', 'M04', 'B07', 'A02', '2024-05-18 00:00:00', '2024-06-08 00:00:00'),
('P26', 'M04', 'B06', 'A02', '2024-05-18 00:00:00', '2024-06-08 00:00:00'),
('P27', 'M05', 'B09', 'A03', '2024-05-20 00:00:00', '2024-06-12 00:00:00'),
('P28', 'M05', 'B08', 'A03', '2024-05-20 00:00:00', '2024-06-12 00:00:00'),
('P29', 'M06', 'B35', 'A01', '2024-05-22 00:00:00', '2024-06-15 00:00:00'),
('P30', 'M06', 'B10', 'A01', '2024-05-22 00:00:00', '2024-06-15 00:00:00'),
('P31', 'M07', 'B11', 'A02', '2024-05-24 00:00:00', '2024-06-18 00:00:00'),
('P32', 'M07', 'B14', 'A02', '2024-05-24 00:00:00', '2024-06-18 00:00:00'),
('P33', 'M08', 'B13', 'A03', '2024-05-26 00:00:00', '2024-06-20 00:00:00'),
('P34', 'M08', 'B16', 'A03', '2024-05-26 00:00:00', '2024-06-20 00:00:00'),
('P35', 'M09', 'B15', 'A01', '2024-05-28 00:00:00', '2024-06-22 00:00:00'),
('P36', 'M09', 'B32', 'A01', '2024-05-28 00:00:00', '2024-06-22 00:00:00'),
('P37', 'M10', 'B17', 'A02', '2024-05-30 00:00:00', NULL),
('P38', 'M10', 'B35', 'A02', '2024-05-30 00:00:00', NULL),
('P39', 'M11', 'B19', 'A03', '2024-06-01 00:00:00', NULL),
('P40', 'M11', 'B21', 'A03', '2024-06-01 00:00:00', NULL),
('P41', 'M12', 'B23', 'A01', '2024-06-03 00:00:00', NULL),
('P42', 'M12', 'B22', 'A01', '2024-06-03 00:00:00', NULL),
('P43', 'M13', 'B23', 'A02', '2024-06-05 00:00:00', '2024-06-30 00:00:00'),
('P44', 'M13', 'B25', 'A02', '2024-06-05 00:00:00', '2024-06-30 00:00:00'),
('P45', 'M14', 'B26', 'A03', '2024-06-07 08:06:40', '2024-06-14 11:23:09'),
('P46', 'M14', 'B27', 'A03', '2024-06-07 08:06:40', '2024-06-14 11:23:09'),
('P47', 'M15', 'B29', 'A01', '2024-06-09 00:00:00', NULL),
('P48', 'M15', 'B28', 'A01', '2024-06-09 00:00:00', NULL),
('P49', 'M16', 'B33', 'A02', '2024-06-11 09:08:45', '2024-06-24 11:23:09'),
('P50', 'M16', 'B30', 'A02', '2024-06-11 09:08:45', '2024-06-24 11:23:09'),
('P51', 'M16', 'B32', 'A01', '2024-06-11 09:08:45', '2024-07-18 16:00:00');

--
-- Triggers `peminjaman`
--
DELIMITER $$
CREATE TRIGGER `check_stok_sebelum_peminjaman` BEFORE INSERT ON `peminjaman` FOR EACH ROW BEGIN
    DECLARE stok_buku INT;

    SELECT stok INTO stok_buku
    FROM judul
    WHERE kd_judul = NEW.kd_buku;

    IF stok_buku <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stok buku sudah habis, tidak bisa melakukan peminjaman.';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_buku_populer` AFTER INSERT ON `peminjaman` FOR EACH ROW BEGIN
    DECLARE jumlah INT;
    SET jumlah = 1;

    UPDATE vw_buku_populer AS vbp
    JOIN (
        SELECT j.kd_judul, COUNT(p.kd_pinjam) AS jumlah_peminjaman
        FROM peminjaman p
        JOIN buku b ON p.kd_buku = b.kd_buku
        JOIN judul j ON b.kd_judul = j.kd_judul
        GROUP BY j.kd_judul
        HAVING jumlah_peminjaman > 1
    ) AS popular_books ON vbp.judul_buku = popular_books.kd_judul
    SET vbp.jumlah_peminjaman = popular_books.jumlah_peminjaman;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_stok_after_peminjaman` AFTER INSERT ON `peminjaman` FOR EACH ROW BEGIN
    DECLARE jumlah INT;
    SET jumlah = 1;
    
    UPDATE judul
    SET stok = stok - jumlah
    WHERE kd_judul = NEW.kd_buku;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_buku_populer`
-- (See below for the actual view)
--
CREATE TABLE `vw_buku_populer` (
`judul_buku` varchar(255)
,`jumlah_peminjaman` bigint(21)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_buku_terlambat`
-- (See below for the actual view)
--
CREATE TABLE `vw_buku_terlambat` (
`kd_pinjam` char(10)
,`nama_mahasiswa` varchar(100)
,`judul_buku` varchar(255)
,`tgl_pinjam` datetime
,`tgl_kembali` datetime
,`batas_waktu` datetime
,`denda` int(11)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_laporan_peminjaman_mahasiswa`
-- (See below for the actual view)
--
CREATE TABLE `vw_laporan_peminjaman_mahasiswa` (
`kd_mahasiswa` char(3)
,`nama_mahasiswa` varchar(100)
,`judul_buku` varchar(255)
,`tgl_pinjam` datetime
,`tgl_kembali` datetime
,`status` varchar(50)
);

-- --------------------------------------------------------

--
-- Structure for view `vw_buku_populer`
--
DROP TABLE IF EXISTS `vw_buku_populer`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_buku_populer`  AS SELECT `j`.`judul_buku` AS `judul_buku`, count(`p`.`kd_pinjam`) AS `jumlah_peminjaman` FROM ((`peminjaman` `p` join `buku` `b` on(`p`.`kd_buku` = `b`.`kd_buku`)) join `judul` `j` on(`b`.`kd_judul` = `j`.`kd_judul`)) GROUP BY `j`.`judul_buku` HAVING count(`p`.`kd_pinjam`) > 1 ;

-- --------------------------------------------------------

--
-- Structure for view `vw_buku_terlambat`
--
DROP TABLE IF EXISTS `vw_buku_terlambat`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_buku_terlambat`  AS SELECT `p`.`kd_pinjam` AS `kd_pinjam`, `m`.`nama_mahasiswa` AS `nama_mahasiswa`, `j`.`judul_buku` AS `judul_buku`, `p`.`tgl_pinjam` AS `tgl_pinjam`, `p`.`tgl_kembali` AS `tgl_kembali`, `p`.`batas_waktu` AS `batas_waktu`, `p`.`denda` AS `denda` FROM (((`peminjaman` `p` join `mahasiswa` `m` on(`p`.`kd_mahasiswa` = `m`.`kd_mahasiswa`)) join `buku` `b` on(`p`.`kd_buku` = `b`.`kd_buku`)) join `judul` `j` on(`b`.`kd_judul` = `j`.`kd_judul`)) WHERE `p`.`status` = 'Terlambat' ;

-- --------------------------------------------------------

--
-- Structure for view `vw_laporan_peminjaman_mahasiswa`
--
DROP TABLE IF EXISTS `vw_laporan_peminjaman_mahasiswa`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_laporan_peminjaman_mahasiswa`  AS SELECT `m`.`kd_mahasiswa` AS `kd_mahasiswa`, `m`.`nama_mahasiswa` AS `nama_mahasiswa`, `j`.`judul_buku` AS `judul_buku`, `p`.`tgl_pinjam` AS `tgl_pinjam`, `p`.`tgl_kembali` AS `tgl_kembali`, `p`.`status` AS `status` FROM (((`mahasiswa` `m` join `peminjaman` `p` on(`m`.`kd_mahasiswa` = `p`.`kd_mahasiswa`)) join `buku` `b` on(`p`.`kd_buku` = `b`.`kd_buku`)) join `judul` `j` on(`b`.`kd_judul` = `j`.`kd_judul`)) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`kd_admin`);

--
-- Indexes for table `buku`
--
ALTER TABLE `buku`
  ADD PRIMARY KEY (`kd_buku`),
  ADD KEY `kd_judul` (`kd_judul`);

--
-- Indexes for table `judul`
--
ALTER TABLE `judul`
  ADD PRIMARY KEY (`kd_judul`);

--
-- Indexes for table `mahasiswa`
--
ALTER TABLE `mahasiswa`
  ADD PRIMARY KEY (`kd_mahasiswa`);

--
-- Indexes for table `peminjaman`
--
ALTER TABLE `peminjaman`
  ADD PRIMARY KEY (`kd_pinjam`),
  ADD KEY `kd_mahasiswa` (`kd_mahasiswa`),
  ADD KEY `kd_buku` (`kd_buku`),
  ADD KEY `kd_admin` (`kd_admin`);

--
-- Constraints for dumped tables
--

--
-- Constraints for table `buku`
--
ALTER TABLE `buku`
  ADD CONSTRAINT `buku_ibfk_1` FOREIGN KEY (`kd_judul`) REFERENCES `judul` (`kd_judul`);

--
-- Constraints for table `peminjaman`
--
ALTER TABLE `peminjaman`
  ADD CONSTRAINT `peminjaman_ibfk_1` FOREIGN KEY (`kd_mahasiswa`) REFERENCES `mahasiswa` (`kd_mahasiswa`),
  ADD CONSTRAINT `peminjaman_ibfk_2` FOREIGN KEY (`kd_buku`) REFERENCES `buku` (`kd_buku`),
  ADD CONSTRAINT `peminjaman_ibfk_3` FOREIGN KEY (`kd_admin`) REFERENCES `admin` (`kd_admin`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
