-- База данных пенитенциарной системы
-- Удаление существующих таблиц
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS user_roles CASCADE;
DROP TABLE IF EXISTS services CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS payment_methods CASCADE;
DROP TABLE IF EXISTS status_orders CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS roles CASCADE;

-- Создание таблицы ролей
CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

-- Создание таблицы пользователей (персонал и заключенные)
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    surname VARCHAR(50),
    lastname VARCHAR(50),
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    address VARCHAR(200),
    medical_card_number VARCHAR(20), -- Номер удостоверения для персонала / Номер заключенного
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Связующая таблица для many-to-many связи пользователей и ролей
CREATE TABLE user_roles (
    user_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE
);

-- Создание таблицы категорий услуг
CREATE TABLE categories (
    category_services_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Создание таблицы услуг
CREATE TABLE services (
    services_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    category_services_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_services_id) REFERENCES categories(category_services_id) ON DELETE RESTRICT
);

-- Создание таблицы статусов назначений
CREATE TABLE status_orders (
    status_order_id SERIAL PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Создание таблицы назначений (appointments)
CREATE TABLE appointments (
    appointment_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    services_id INTEGER NOT NULL,
    order_date TIMESTAMP NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0 AND quantity <= 10000),
    status_order_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (services_id) REFERENCES services(services_id) ON DELETE RESTRICT,
    FOREIGN KEY (status_order_id) REFERENCES status_orders(status_order_id) ON DELETE RESTRICT
);

-- Создание таблицы методов оплаты
CREATE TABLE payment_methods (
    payment_method_id SERIAL PRIMARY KEY,
    method_name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Создание таблицы платежей
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    payment_status VARCHAR(20) NOT NULL,
    payment_date TIMESTAMP NOT NULL,
    appointment_id INTEGER NOT NULL,
    payment_method_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE,
    FOREIGN KEY (payment_method_id) REFERENCES payment_methods(payment_method_id) ON DELETE RESTRICT
);

-- Создание таблицы отзывов
CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    services_id INTEGER NOT NULL,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment VARCHAR(1000),
    review_date TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (services_id) REFERENCES services(services_id) ON DELETE CASCADE
);

-- 1. Заполнение ролей (тюремная тематика)
INSERT INTO roles (role_name) VALUES 
('ROLE_ADMIN'),           -- Администратор системы
('ROLE_GUARD'),           -- Надзиратель
('ROLE_INMATE');          -- Заключенный

-- 2. Заполнение статусов назначений
INSERT INTO status_orders (status_name) VALUES 
('Новый'),                -- Новое назначение
('В процессе'),           -- Назначение выполняется
('Завершено'),            -- Назначение завершено
('Отменено');             -- Назначение отменено

-- 3. Заполнение методов оплаты
INSERT INTO payment_methods (method_name) VALUES 
('Наличные'),
('Банковская карта'),
('Безналичный расчет');

-- 4. Заполнение категорий услуг (тюремная тематика)
INSERT INTO categories (category_name) VALUES 
('Медицинские услуги'),
('Образовательные программы'),
('Рабочие программы'),
('Психологическая помощь'),
('Юридические консультации'),
('Социальная реабилитация'),
('Спортивные мероприятия');

-- 5. Заполнение пользователей (персонал и заключенные)
INSERT INTO users (name, surname, lastname, email, password, phone, address, medical_card_number, active) VALUES 
-- Администраторы
('Иван', 'Петров', 'Сергеевич', 'admin@prison.gov.ru', '$2a$10$7B1uC0eQZ9Q9Q9Q9Q9Q9QeQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', '+79161234567', 'ул. Тюремная, 1', 'ADM001', true),
('Мария', 'Сидорова', 'Ивановна', 'admin.sidorova@prison.gov.ru', '$2a$10$7B1uC0eQZ9Q9Q9Q9Q9Q9QeQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', '+79161234568', 'ул. Тюремная, 1', 'ADM002', true),

-- Надзиратели
('Александр', 'Смирнов', 'Викторович', 'guard.smirnov@prison.gov.ru', '$2a$10$D0ct0r123456789012345uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', '+79161234569', 'ул. Тюремная, 1', 'GRD001', true),
('Елена', 'Козлова', 'Петровна', 'guard.kozlova@prison.gov.ru', '$2a$10$D0ct0r123456789012345uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', '+79161234570', 'ул. Тюремная, 1', 'GRD002', true),
('Дмитрий', 'Васильев', 'Олегович', 'guard.vasiliev@prison.gov.ru', '$2a$10$D0ct0r123456789012345uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', '+79161234571', 'ул. Тюремная, 1', 'GRD003', true),
('Ольга', 'Иванова', 'Сергеевна', 'guard.ivanova@prison.gov.ru', '$2a$10$D0ct0r123456789012345uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', '+79161234572', 'ул. Тюремная, 1', 'GRD004', true),

-- Заключенные
('Сергей', 'Николаев', 'Александрович', 'inmate.nikolaev@prison.gov.ru', '$2a$10$P4t13nt12345678901234uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', NULL, 'Камера 3-15', 'INM001', true),
('Анна', 'Федорова', 'Дмитриевна', 'inmate.fedorova@prison.gov.ru', '$2a$10$P4t13nt12345678901234uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', NULL, 'Камера 2-08', 'INM002', true),
('Михаил', 'Алексеев', 'Игоревич', 'inmate.alekseev@prison.gov.ru', '$2a$10$P4t13nt12345678901234uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', NULL, 'Камера 1-22', 'INM003', true),
('Татьяна', 'Павлова', 'Витальевна', 'inmate.pavlova@prison.gov.ru', '$2a$10$P4t13nt12345678901234uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', NULL, 'Камера 4-05', 'INM004', true),
('Владимир', 'Соколов', 'Петрович', 'inmate.sokolov@prison.gov.ru', '$2a$10$P4t13nt12345678901234uQZ9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q9Q', NULL, 'Камера 3-10', 'INM005', true);

-- 6. Назначение ролей пользователям
INSERT INTO user_roles (user_id, role_id) VALUES 
-- Администраторы
(1, 1), (2, 1),
-- Надзиратели
(3, 2), (4, 2), (5, 2), (6, 2),
-- Заключенные
(7, 3), (8, 3), (9, 3), (10, 3), (11, 3);

-- 7. Заполнение услуг (тюремная тематика)
INSERT INTO services (name, description, price, category_services_id) VALUES 
-- Медицинские услуги (category_services_id = 1)
('Медицинский осмотр', 'Плановый медицинский осмотр заключенного', 0.00, 1),
('Стоматологическая помощь', 'Лечение и профилактика заболеваний зубов', 500.00, 1),
('Консультация врача-терапевта', 'Консультация и осмотр врачом-терапевтом', 300.00, 1),
('Физиотерапия', 'Физиотерапевтические процедуры для реабилитации', 400.00, 1),
('Медицинские анализы', 'Лабораторные анализы крови и мочи', 250.00, 1),
('Вакцинация', 'Профилактические прививки', 200.00, 1),
('ЭКГ исследование', 'Электрокардиограмма', 350.00, 1),

-- Образовательные программы (category_services_id = 2)
('Основы грамотности', 'Обучение чтению и письму', 0.00, 2),
('Среднее образование', 'Программа получения среднего образования', 0.00, 2),
('Профессиональное обучение', 'Обучение рабочим профессиям', 0.00, 2),
('Компьютерная грамотность', 'Обучение основам работы с компьютером', 0.00, 2),
('Иностранные языки', 'Изучение иностранных языков', 0.00, 2),
('Библиотечные услуги', 'Доступ к библиотеке и книгам', 0.00, 2),

-- Рабочие программы (category_services_id = 3)
('Швейная мастерская', 'Работа в швейной мастерской', 0.00, 3),
('Столярная мастерская', 'Работа в столярной мастерской', 0.00, 3),
('Сельскохозяйственные работы', 'Работа на прилегающей территории', 0.00, 3),
('Уборка помещений', 'Работы по уборке и поддержанию порядка', 0.00, 3),
('Кухонные работы', 'Работа на кухне учреждения', 0.00, 3),

-- Психологическая помощь (category_services_id = 4)
('Индивидуальная консультация психолога', 'Индивидуальная беседа с психологом', 0.00, 4),
('Групповая терапия', 'Групповые занятия с психологом', 0.00, 4),
('Реабилитационная программа', 'Программа психологической реабилитации', 0.00, 4),
('Консультация по адаптации', 'Помощь в адаптации к условиям содержания', 0.00, 4),

-- Юридические консультации (category_services_id = 5)
('Консультация юриста', 'Консультация по юридическим вопросам', 0.00, 5),
('Помощь в оформлении документов', 'Помощь в подготовке документов', 0.00, 5),
('Консультация по условно-досрочному освобождению', 'Консультация по вопросам УДО', 0.00, 5),

-- Социальная реабилитация (category_services_id = 6)
('Социальная адаптация', 'Программа социальной адаптации', 0.00, 6),
('Профориентация', 'Консультации по выбору профессии', 0.00, 6),
('Подготовка к освобождению', 'Программа подготовки к освобождению', 0.00, 6),
('Связь с семьей', 'Организация связи с родственниками', 0.00, 6),

-- Спортивные мероприятия (category_services_id = 7)
('Тренажерный зал', 'Занятия в тренажерном зале', 0.00, 7),
('Футбол', 'Игра в футбол на спортивной площадке', 0.00, 7),
('Волейбол', 'Игра в волейбол', 0.00, 7),
('Бег', 'Занятия бегом на спортивной площадке', 0.00, 7),
('Настольный теннис', 'Игра в настольный теннис', 0.00, 7);

-- 8. Заполнение назначений
INSERT INTO appointments (user_id, services_id, order_date, quantity, status_order_id) VALUES 
-- Назначения для заключенных
(7, 1, '2024-11-10 09:00:00', 1, 2),   -- Медицинский осмотр
(7, 8, '2024-11-15 10:00:00', 1, 2),   -- Образовательная программа
(7, 16, '2024-11-20 11:00:00', 1, 4),  -- Рабочая программа
(8, 1, '2024-11-11 14:00:00', 1, 2),   -- Медицинский осмотр
(8, 19, '2024-11-18 15:00:00', 1, 2),  -- Психологическая помощь
(8, 23, '2024-11-25 16:00:00', 1, 1),  -- Юридическая консультация
(9, 8, '2024-11-12 10:00:00', 1, 4),   -- Образовательная программа
(9, 17, '2024-11-19 11:00:00', 1, 2),  -- Рабочая программа
(9, 28, '2024-11-26 12:00:00', 1, 1),  -- Спортивное мероприятие
(10, 1, '2024-11-13 13:00:00', 1, 4),  -- Медицинский осмотр
(10, 20, '2024-11-20 14:00:00', 1, 2), -- Психологическая помощь
(10, 32, '2024-11-27 15:00:00', 1, 1), -- Спортивное мероприятие
(11, 24, '2024-11-14 16:00:00', 1, 2), -- Социальная реабилитация
(11, 29, '2024-11-21 09:00:00', 1, 1), -- Спортивное мероприятие
(11, 25, '2024-11-28 10:00:00', 1, 2); -- Социальная реабилитация

-- 9. Заполнение платежей
INSERT INTO payments (payment_status, payment_date, appointment_id, payment_method_id) VALUES 
('completed', '2024-11-10 09:30:00', 1, 2),  -- Медицинский осмотр (бесплатно, но запись есть)
('pending', '2024-11-15 10:30:00', 2, 1),    -- Образовательная программа
('completed', '2024-11-20 11:30:00', 3, 3),  -- Рабочая программа
('completed', '2024-11-11 14:30:00', 4, 2),  -- Медицинский осмотр
('cancelled', '2024-11-18 15:30:00', 5, 1),  -- Психологическая помощь
('pending', '2024-11-25 16:30:00', 6, 3),    -- Юридическая консультация
('completed', '2024-11-12 10:30:00', 7, 2),  -- Образовательная программа
('completed', '2024-11-19 11:30:00', 8, 1),  -- Рабочая программа
('pending', '2024-11-26 12:30:00', 9, 2),    -- Спортивное мероприятие
('completed', '2024-11-13 13:30:00', 10, 3); -- Медицинский осмотр

-- 10. Заполнение отзывов
INSERT INTO reviews (user_id, services_id, rating, comment, review_date) VALUES 
(7, 1, 5, 'Медицинский осмотр прошел профессионально, врач внимательный и вежливый.', '2024-11-10 12:00:00'),
(7, 8, 4, 'Образовательная программа помогает получить новые знания и навыки.', '2024-11-15 13:00:00'),
(8, 1, 5, 'Качественное медицинское обслуживание, все процедуры выполнены аккуратно.', '2024-11-11 15:00:00'),
(8, 19, 5, 'Психологическая помощь очень важна для адаптации, консультации полезные.', '2024-11-18 16:00:00'),
(9, 8, 4, 'Хорошая образовательная программа, но хотелось бы больше практики.', '2024-11-12 11:30:00'),
(10, 1, 5, 'Медицинское обслуживание на высоком уровне, врачи профессиональные.', '2024-11-13 14:00:00'),
(11, 24, 5, 'Программа социальной реабилитации помогает подготовиться к жизни после освобождения.', '2024-11-14 17:00:00');

SELECT 'База данных пенитенциарной системы успешно заполнена!' as message;

