BEGIN;

CREATE SCHEMA learning;

CREATE TYPE learning.SUBMISSION_TYPE AS
ENUM ( 'INDIVIDUAL', 'GRUPAL' );

CREATE TYPE learning.SUBMISSION_STATUS AS
ENUM ( 'PENDIENTE', 'ENVIADO', 'ENVIADO_FUERA_DE_HORARIO', 'NO_ENVIADO', 'APROBADO', 'CORREGIR', 'DESAPROBADO' );

CREATE TABLE learning.unit_messages(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	unit_id INT NOT NULL,
	text_content TEXT NOT NULL,
	created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	deleted_at TIMESTAMPTZ,

	FOREIGN KEY ( unit_id ) REFERENCES academic.units( id )
);

CREATE INDEX idx_um_unit ON learning.unit_messages( unit_id );

CREATE TABLE learning.discussion_threads(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	course_member_id INT NOT NULL,
	unit_id INT NOT NULL,
	title VARCHAR( 255 ) NOT NULL,
	body TEXT NOT NULL,
	created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	closed_at TIMESTAMPTZ,

	FOREIGN KEY ( course_member_id ) REFERENCES academic.course_members( id ),
	FOREIGN KEY ( unit_id ) REFERENCES academic.units( id )
);

CREATE INDEX idx_threads_unit ON learning.discussion_threads( unit_id );

CREATE TABLE learning.thread_comments(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	course_member_id INT NOT NULL,
	thread_id INT NOT NULL,
	body TEXT NOT NULL,
	created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	deleted_at TIMESTAMPTZ,

	FOREIGN KEY ( course_member_id ) REFERENCES academic.course_members( id ),
	FOREIGN KEY ( thread_id ) REFERENCES learning.discussion_threads( id )
);

CREATE INDEX idx_comments_thread ON learning.thread_comments( thread_id );

CREATE TABLE learning.tasks(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	unit_id INT NOT NULL,
	title VARCHAR( 255 ) NOT NULL,
	task_content TEXT,
	task_type learning.SUBMISSION_TYPE NOT NULL DEFAULT 'INDIVIDUAL',
	created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	release_at TIMESTAMPTZ NOT NULL DEFAULT now(),
	deadline TIMESTAMPTZ,
	attempt_limit SMALLINT,

	FOREIGN KEY ( unit_id ) REFERENCES academic.units( id )
);

CREATE INDEX idx_tasks_unit ON learning.tasks( unit_id );

CREATE TABLE learning.submissions(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	task_id INT NOT NULL,
	course_member_id INT NOT NULL,
	group_id INT,
	grade SMALLINT,
	status learning.SUBMISSION_STATUS NOT NULL DEFAULT 'PENDIENTE',
	submitted_at TIMESTAMPTZ NOT NULL DEFAULT now(),

	FOREIGN KEY ( task_id ) REFERENCES learning.tasks( id ),
	FOREIGN KEY ( course_member_id ) REFERENCES academic.course_members( id ),
	FOREIGN KEY ( group_id ) REFERENCES academic.student_groups( id )
);

CREATE INDEX idx_subs_task ON learning.submissions( task_id );
CREATE INDEX idx_subs_member ON learning.submissions( course_member_id );
CREATE INDEX idx_subs_group ON learning.submissions( group_id );

CREATE TABLE learning.attachments(
	id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	unit_message_id INT,
	task_id INT,
	submission_id INT,
	file_url VARCHAR( 255 ) NOT NULL,
	uploaded_at TIMESTAMPTZ NOT NULL DEFAULT now(),

	FOREIGN KEY ( unit_message_id ) REFERENCES learning.unit_messages( id ),
	FOREIGN KEY ( task_id ) REFERENCES learning.tasks( id ),
	FOREIGN KEY ( submission_id ) REFERENCES learning.submissions( id ),

	CONSTRAINT check_attachment_type CHECK (
        ( unit_message_id IS NOT NULL AND task_id IS NULL AND submission_id IS NULL ) OR
        ( unit_message_id IS NULL AND task_id IS NOT NULL AND submission_id IS NULL ) OR
		( unit_message_id IS NULL AND task_id IS NULL AND submission_id IS NOT NULL )
    )
);

CREATE INDEX idx_att_message ON learning.attachments( unit_message_id );
CREATE INDEX idx_att_task ON learning.attachments( task_id );
CREATE INDEX idx_att_submission ON learning.attachments( submission_id );

COMMIT;