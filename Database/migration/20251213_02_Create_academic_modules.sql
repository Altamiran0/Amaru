BEGIN;

CREATE SCHEMA academic;

CREATE TYPE academic.COURSE_ROLE AS 
ENUM ( 'TEACHER', 'STUDENT' );

CREATE TABLE academic.courses(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	course_name VARCHAR( 255 ) NOT NULL,
	description TEXT,
	created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	closed_at TIMESTAMPTZ -- 'Un curso cerrado no permite escribir nueva informacion.'
);

CREATE TABLE academic.course_members(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	user_id INT NOT NULL,
	course_id INT NOT NULL,
	role_in_course academic.COURSE_ROLE NOT NULL DEFAULT 'STUDENT',
	united_in TIMESTAMPTZ NOT NULL DEFAULT now(),
	left_in TIMESTAMPTZ,

	FOREIGN KEY ( user_id ) REFERENCES authentication.users( id ),
	FOREIGN KEY ( course_id ) REFERENCES academic.courses( id )
);

CREATE INDEX idx_members_user ON academic.course_members( user_id) ;
CREATE INDEX idx_members_course ON academic.course_members( course_id );

CREATE TABLE academic.student_groups(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	course_id INT NOT NULL,
	group_name VARCHAR( 255 ) NOT NULL,
	created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	deleted_at TIMESTAMPTZ,

	FOREIGN KEY ( course_id ) REFERENCES academic.courses( id )
);

CREATE INDEX idx_groups_course ON academic.student_groups( course_id );

CREATE TABLE academic.members_group(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	course_member_id INT NOT NULL,
	group_id INT NOT NULL,
	united_in TIMESTAMPTZ NOT NULL DEFAULT now(),
	left_in TIMESTAMPTZ,

	FOREIGN KEY ( course_member_id ) REFERENCES academic.course_members( id ),
	FOREIGN KEY ( group_id ) REFERENCES academic.student_groups( id )
);

CREATE INDEX idx_mg_member ON academic.members_group( course_member_id );
CREATE INDEX idx_mg_group ON academic.members_group( group_id );

CREATE TABLE academic.units(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	course_id INT NOT NULL,
	unit_name VARCHAR( 255 ) NOT NULL,
	created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	release_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	deleted_at TIMESTAMPTZ,

	FOREIGN KEY ( course_id ) REFERENCES academic.courses( id )
);

CREATE INDEX idx_units_course ON academic.units( course_id );

COMMIT;