-- public.dataset definition

-- Drop table

-- DROP TABLE public.dataset;

CREATE TABLE public.dataset (
	id serial4 NOT NULL,
	genre int4 NOT NULL,
	poste float8 NOT NULL,
	nombre_experiences_precedentes float8 NOT NULL,
	annee_experience_totale float8 NOT NULL,
	annees_dans_l_entreprise float8 NOT NULL,
	annees_dans_le_poste_actuel int4 NOT NULL,
	a_quitte_l_entreprise int4 NOT NULL,
	distance_domicile_travail int4 NOT NULL,
	niveau_education int4 NOT NULL,
	frequence_deplacement int4 NOT NULL,
	annees_depuis_la_derniere_promotion float8 NOT NULL,
	note_evaluation_precedente int4 NOT NULL,
	note_evaluation_actuelle float8 NOT NULL,
	heure_supplementaires int4 NOT NULL,
	augmentation_salaire_precedente int4 NOT NULL,
	fe1_tranche_salariale int4 NOT NULL,
	fe2_satisfaction_globale int4 NOT NULL,
	fe3_tranche_age int4 NOT NULL,
	statut_marital_divorce int4 NOT NULL,
	statut_marital_marie int4 NOT NULL,
	departement_consulting int4 NOT NULL,
	departement_ressources_humaines int4 NOT NULL,
	CONSTRAINT dataset_pkey PRIMARY KEY (id)
);


-- public.inputs definition

-- Drop table

-- DROP TABLE public.inputs;

CREATE TABLE public.inputs (
	id serial4 NOT NULL,
	created_at timestamptz DEFAULT now() NOT NULL,
	genre int4 NOT NULL,
	poste float8 NOT NULL,
	nombre_experiences_precedentes float8 NOT NULL,
	annee_experience_totale float8 NOT NULL,
	annees_dans_l_entreprise float8 NOT NULL,
	annees_dans_le_poste_actuel int4 NOT NULL,
	distance_domicile_travail int4 NOT NULL,
	niveau_education int4 NOT NULL,
	frequence_deplacement int4 NOT NULL,
	annees_depuis_la_derniere_promotion float8 NOT NULL,
	note_evaluation_precedente int4 NOT NULL,
	note_evaluation_actuelle float8 NOT NULL,
	heure_supplementaires int4 NOT NULL,
	augmentation_salaire_precedente int4 NOT NULL,
	fe1_tranche_salariale int4 NOT NULL,
	fe2_satisfaction_globale int4 NOT NULL,
	fe3_tranche_age int4 NOT NULL,
	statut_marital_divorce int4 NOT NULL,
	statut_marital_marie int4 NOT NULL,
	departement_consulting int4 NOT NULL,
	departement_ressources_humaines int4 NOT NULL,
	CONSTRAINT inputs_pkey PRIMARY KEY (id)
);


-- public.predictions definition

-- Drop table

-- DROP TABLE public.predictions;

CREATE TABLE public.predictions (
	id serial4 NOT NULL,
	created_at timestamptz DEFAULT now() NOT NULL,
	input_id int4 NOT NULL,
	classe_predite int4 NOT NULL,
	probabilite float8 NOT NULL,
	CONSTRAINT predictions_input_id_key UNIQUE (input_id),
	CONSTRAINT predictions_pkey PRIMARY KEY (id),
	CONSTRAINT predictions_input_id_fkey FOREIGN KEY (input_id) REFERENCES public.inputs(id)
);