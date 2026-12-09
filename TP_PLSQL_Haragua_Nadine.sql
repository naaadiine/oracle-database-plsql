/*==========================================================
  TP : Programmation PL/SQL sous Oracle
  Étudiante : Nadine Haragua
  Filière : Intelligence Artificielle et Cybersécurité
  Établissement : ENSA Béni Mellal

  Objectif :
  Mise en œuvre des notions fondamentales de PL/SQL :
  - Variables et structures de contrôle
  - Manipulation de données SQL
  - Curseurs
  - Gestion des exceptions
  - Procédures et fonctions
==========================================================*/

SET SERVEROUTPUT ON;

/* ============================================================================
   PARTIE 0 : MISE EN PLACE DE L'ENVIRONNEMENT
   ============================================================================ */

-- Vérification de la connexion et de la table DUAL
SELECT 1 AS test_connexion FROM dual;

-- Réinitialisation et création des tables DEPT et EMP
DROP TABLE emp;
DROP TABLE dept;

CREATE TABLE dept (
    deptno NUMBER(2)    PRIMARY KEY,
    dname  VARCHAR2(20) NOT NULL,
    loc    VARCHAR2(20)
);

CREATE TABLE emp (
    empno    NUMBER(4)    PRIMARY KEY,
    ename    VARCHAR2(20) NOT NULL,
    job      VARCHAR2(20),
    mgr      NUMBER(4),
    hiredate DATE,
    sal      NUMBER(8,2),
    comm     NUMBER(8,2),
    deptno   NUMBER(2)    REFERENCES dept(deptno)
);

INSERT INTO dept VALUES (10, 'DIRECTION',    'RABAT');
INSERT INTO dept VALUES (20, 'INFORMATIQUE', 'CASABLANCA');
INSERT INTO dept VALUES (30, 'COMMERCIAL',   'MARRAKECH');
INSERT INTO dept VALUES (40, 'LOGISTIQUE',   'TANGER');

INSERT INTO emp VALUES (7369, 'SMITH',  'ANALYSTE',  7566, DATE '2019-12-17', 1800, NULL, 20);
INSERT INTO emp VALUES (7499, 'ALLEN',  'VENDEUR',   7698, DATE '2020-02-20', 2600, 300,  30);
INSERT INTO emp VALUES (7521, 'WARD',   'VENDEUR',   7698, DATE '2020-02-22', 2250, 500,  30);
INSERT INTO emp VALUES (7566, 'JONES',  'MANAGER',   7839, DATE '2018-04-02', 4975, NULL, 20);
INSERT INTO emp VALUES (7654, 'MARTIN', 'VENDEUR',   7698, DATE '2021-09-28', 2250, 1400, 30);
INSERT INTO emp VALUES (7698, 'BLAKE',  'MANAGER',   7839, DATE '2018-05-01', 4850, NULL, 30);
INSERT INTO emp VALUES (7782, 'CLARK',  'MANAGER',   7839, DATE '2018-06-09', 4450, NULL, 10);
INSERT INTO emp VALUES (7788, 'SCOTT',  'ANALYSTE',  7566, DATE '2022-04-19', 3800, NULL, 20);
INSERT INTO emp VALUES (7839, 'KING',   'PRESIDENT', NULL, DATE '2017-11-17', 7000, NULL, 10);
INSERT INTO emp VALUES (7844, 'TURNER', 'VENDEUR',   7698, DATE '2021-09-08', 2500, 0,    30);
INSERT INTO emp VALUES (7876, 'ADAMS',  'ASSISTANT', 7788, DATE '2023-05-23', 1400, NULL, 20);
INSERT INTO emp VALUES (7900, 'JAMES',  'ASSISTANT', 7698, DATE '2023-12-03', 1250, NULL, 30);
INSERT INTO emp VALUES (7902, 'FORD',   'ANALYSTE',  7566, DATE '2019-12-03', 3800, NULL, 20);
INSERT INTO emp VALUES (7934, 'MILLER', 'ASSISTANT', 7782, DATE '2024-01-23', 1600, NULL, 10);

COMMIT;

SELECT COUNT(*) AS nb_employes FROM emp;


/* ============================================================================
   PARTIE 1 : BLOCS, VARIABLES ET STRUCTURES DE CONTRÔLE
   ============================================================================ */

/*
Exercice 1.1
*/
-- Rôle du bloc : initialiser un enregistrement employé avec %TYPE et %ROWTYPE,
-- calculer le salaire annuel et le revenu total (avec NVL), puis afficher la fiche.
-- Variables importantes : c_ecole (constante école), v_salaire (salaire de base),
-- v_emp (ligne employé), v_sal_annuel, v_revenu_total.
DECLARE
    /* Commentaire multi-lignes :
       Déclaration d'une constante, d'une variable typée sur EMP.SAL
       et d'un enregistrement complet de type EMP%ROWTYPE. */
    c_ecole        CONSTANT VARCHAR2(50) := 'ENSA Beni Mellal';
    v_salaire      emp.sal%TYPE          := 3200;
    v_emp          emp%ROWTYPE;
    v_sal_annuel   NUMBER(10,2);
    v_revenu_total NUMBER(10,2);
BEGIN
    -- Remplissage manuel des champs de l'enregistrement v_emp
    v_emp.empno  := 8001;
    v_emp.ename  := 'HARAGUA';
    v_emp.job    := 'INGENIEUR IA';
    v_emp.sal    := v_salaire;
    v_emp.comm   := NULL; -- Commission volontairement laissée à NULL
    v_emp.deptno := 20;

    -- Calcul du salaire annuel et du revenu total avec gestion du NULL via NVL
    v_sal_annuel   := v_emp.sal * 12;
    v_revenu_total := v_sal_annuel + NVL(v_emp.comm, 0);

    -- Affichage de l'en-tête avec PUT et NEW_LINE
    DBMS_OUTPUT.PUT('Fiche employé de l''ENSA Beni Mellal (' || c_ecole || ')');
    DBMS_OUTPUT.NEW_LINE;

    -- Affichage des informations avec PUT_LINE et concaténation ||
    DBMS_OUTPUT.PUT_LINE('Nom           : ' || v_emp.ename);
    DBMS_OUTPUT.PUT_LINE('Poste         : ' || v_emp.job);
    DBMS_OUTPUT.PUT_LINE('Salaire mens. : ' || v_emp.sal);
    DBMS_OUTPUT.PUT_LINE('Salaire annuel: ' || v_sal_annuel);
    DBMS_OUTPUT.PUT_LINE('Revenu total  : ' || v_revenu_total);

    IF v_emp.comm IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Pas de commission');
    END IF;
END;
/

/*
Exercice 1.2
*/
-- Rôle du bloc (1.2.a & 1.2.b) : déterminer la catégorie salariale, le taux de prime,
-- la prime et le salaire majoré via IF/ELSIF/ELSE, vérifier l'éligibilité projet,
-- puis réécrire le calcul de la catégorie avec une structure CASE.
-- Variables importantes : v_sal (salaire testé), v_deptno (numéro de département),
-- v_categorie, v_taux, v_prime, v_sal_majore.
DECLARE
    v_sal        NUMBER := 2800;
    v_deptno     NUMBER := 20;
    v_categorie  VARCHAR2(20);
    v_taux       NUMBER(4,2);
    v_prime      NUMBER(10,2);
    v_sal_majore NUMBER(10,2);
BEGIN
    -- a) Branchement IF / ELSIF / ELSE
    IF v_sal < 2000 THEN
        v_categorie := 'Bas';
        v_taux      := 0.15;
    ELSIF v_sal < 4000 THEN
        v_categorie := 'Moyen';
        v_taux      := 0.10;
    ELSE
        v_categorie := 'Élevé';
        v_taux      := 0.05;
    END IF;

    v_prime      := v_sal * v_taux;
    v_sal_majore := v_sal + v_prime;

    DBMS_OUTPUT.PUT_LINE('Catégorie (IF) : ' || v_categorie ||
                         ' | Taux : ' || (v_taux * 100) || '%' ||
                         ' | Prime : ' || v_prime ||
                         ' | Salaire majoré : ' || v_sal_majore);

    -- Condition composée avec AND
    IF v_categorie = 'Moyen' AND v_deptno = 20 THEN
        DBMS_OUTPUT.PUT_LINE('Éligible à la prime projet');
    END IF;

    -- b) Réécriture uniquement du calcul de la catégorie avec CASE
    v_categorie := CASE
                       WHEN v_sal < 2000 THEN 'Bas'
                       WHEN v_sal < 4000 THEN 'Moyen'
                       ELSE 'Élevé'
                   END;

    DBMS_OUTPUT.PUT_LINE('Catégorie (CASE) : ' || v_categorie);
END;
/

-- Rôle du bloc (1.2.c) : illustrer les trois structures de boucles PL/SQL :
-- LOOP...EXIT WHEN (table de 7), WHILE (somme 1..100) et FOR (parité 1..10).
-- Variables importantes : v_i (compteur LOOP), v_n (compteur WHILE),
-- v_somme (cumul 1..100), v_nb_pairs (compteur de nombres pairs).
DECLARE
    v_i        NUMBER := 1;
    v_n        NUMBER := 1;
    v_somme    NUMBER := 0;
    v_nb_pairs NUMBER := 0;
BEGIN
    -- Boucle LOOP avec EXIT WHEN : table de multiplication de 7 (1 à 10)
    DBMS_OUTPUT.PUT_LINE('--- Table de 7 (LOOP) ---');
    LOOP
        EXIT WHEN v_i > 10;
        DBMS_OUTPUT.PUT_LINE('7 x ' || v_i || ' = ' || (7 * v_i));
        v_i := v_i + 1;
    END LOOP;

    -- Boucle WHILE : somme des entiers de 1 à 100
    WHILE v_n <= 100 LOOP
        v_somme := v_somme + v_n;
        v_n     := v_n + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Somme de 1 à 100 (WHILE) : ' || v_somme);

    -- Boucle FOR : entiers de 1 à 10, pair/impair avec MOD et comptage des pairs
    DBMS_OUTPUT.PUT_LINE('--- Parité de 1 à 10 (FOR) ---');
    FOR k IN 1..10 LOOP
        IF MOD(k, 2) = 0 THEN
            DBMS_OUTPUT.PUT_LINE(k || ' est pair');
            v_nb_pairs := v_nb_pairs + 1;
        ELSE
            DBMS_OUTPUT.PUT_LINE(k || ' est impair');
        END IF;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('Nombre de nombres pairs : ' || v_nb_pairs);
END;
/


/* ============================================================================
   PARTIE 2 : PL/SQL ET SQL, MANIPULATION DES DONNÉES
   ============================================================================ */

/*
Exercice 2.1
*/
-- Rôle du bloc : récupérer les informations d'un employé précis (7566) avec SELECT INTO
-- et des variables typées par %TYPE.
-- Variables importantes : v_ename (nom), v_sal (salaire), v_deptno (département).
DECLARE
    v_ename  emp.ename%TYPE;
    v_sal    emp.sal%TYPE;
    v_deptno emp.deptno%TYPE;
BEGIN
    SELECT ename, sal, deptno
    INTO   v_ename, v_sal, v_deptno
    FROM   emp
    WHERE  empno = 7566;

    DBMS_OUTPUT.PUT_LINE('Employé 7566 -> Nom : ' || v_ename ||
                         ' | Salaire : ' || v_sal ||
                         ' | Dept : ' || v_deptno);

    /*
       Cas de test observés (laissés en commentaire pour ne pas interrompre le script) :
       1) Suppression de la clause INTO :
          Erreur de compilation PLS-00428: an INTO clause is expected in this SELECT statement
       2) Remplacement de 7566 par 9999 :
          ORA-01403: no data found
       3) Clause WHERE deptno = 20 (plusieurs lignes retournées) :
          ORA-01422: exact fetch returns more than requested number of rows
    */
END;
/

/*
Exercice 2.2
*/
-- Rôle du bloc : enchaîner un INSERT, un UPDATE conditionnel et un DELETE en contrôlant
-- les attributs implicites SQL%ROWCOUNT et SQL%FOUND, puis valider avec COMMIT.
-- Variables importantes : v_empno, v_ename, v_job, v_sal, v_deptno.
DECLARE
    v_empno  emp.empno%TYPE  := 9001;
    v_ename  emp.ename%TYPE  := 'ALAMI';
    v_job    emp.job%TYPE    := 'DEVELOPPEUR';
    v_sal    emp.sal%TYPE    := 2400;
    v_deptno emp.deptno%TYPE := 20;
BEGIN
    -- a) INSERT avec valeurs issues de variables et HIREDATE = SYSDATE
    INSERT INTO emp (empno, ename, job, mgr, hiredate, sal, comm, deptno)
    VALUES (v_empno, v_ename, v_job, NULL, SYSDATE, v_sal, NULL, v_deptno);

    DBMS_OUTPUT.PUT_LINE('INSERT -> lignes insérées : ' || SQL%ROWCOUNT);

    -- b) UPDATE : +8% sur les salaires du département 30 strictement < 2500
    UPDATE emp
    SET    sal = sal * 1.08
    WHERE  deptno = 30
      AND  sal < 2500;

    IF SQL%FOUND THEN
        DBMS_OUTPUT.PUT_LINE('UPDATE -> augmentation appliquée sur ' || SQL%ROWCOUNT || ' ligne(s).');
    ELSE
        DBMS_OUTPUT.PUT_LINE('UPDATE -> aucune ligne mise à jour (' || SQL%ROWCOUNT || ' ligne).');
    END IF;

    -- c) DELETE : suppression de l'employé 9001
    DELETE FROM emp
    WHERE  empno = v_empno;

    IF SQL%FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Suppression effectuée: ' || SQL%ROWCOUNT || ' ligne(s)');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Aucune ligne supprimée');
    END IF;

    COMMIT;
END;
/


/* ============================================================================
   PARTIE 3 : LES CURSEURS
   ============================================================================ */

/*
Exercice 3.1
*/
-- Rôle du bloc : parcourir tous les employés triés par salaire décroissant avec un
-- curseur explicite et %ROWTYPE, afficher chaque ligne formatée et cumuler la masse salariale.
-- Variables importantes : c_emp (curseur trié par sal DESC), v_emp (ligne courante),
-- v_total (masse salariale cumulée).
DECLARE
    CURSOR c_emp IS
        SELECT *
        FROM   emp
        ORDER BY sal DESC;

    v_emp   c_emp%ROWTYPE;
    v_total NUMBER(12,2) := 0;
BEGIN
    OPEN c_emp;
    LOOP
        FETCH c_emp INTO v_emp;
        EXIT WHEN c_emp%NOTFOUND;

        v_total := v_total + NVL(v_emp.sal, 0);

        DBMS_OUTPUT.PUT_LINE(
            c_emp%ROWCOUNT || '. ' ||
            v_emp.ename || ' | ' ||
            v_emp.job || ' | ' ||
            TO_CHAR(v_emp.hiredate, 'DD/MM/YYYY') || ' | ' ||
            v_emp.sal
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Nombre d''employés lus : ' || c_emp%ROWCOUNT);
    DBMS_OUTPUT.PUT_LINE('Masse salariale totale : ' || v_total);

    CLOSE c_emp;
END;
/

/*
Exercice 3.2
*/
-- Rôle du bloc (3.2.a) : utiliser un curseur paramétré c_dep(p_deptno) avec ouverture,
-- boucle FETCH et fermeture explicites sur les départements 10, 20, 30 et 40.
-- Variables importantes : c_dep (curseur paramétré), v_ename, v_sal, v_total_dept.
DECLARE
    CURSOR c_dep(p_deptno NUMBER) IS
        SELECT ename, sal
        FROM   emp
        WHERE  deptno = p_deptno;

    v_ename      emp.ename%TYPE;
    v_sal        emp.sal%TYPE;
    v_total_dept NUMBER(12,2);
BEGIN
    FOR d IN (SELECT deptno FROM (SELECT 10 AS deptno FROM dual UNION ALL
                                   SELECT 20 FROM dual UNION ALL
                                   SELECT 30 FROM dual UNION ALL
                                   SELECT 40 FROM dual)) LOOP
        v_total_dept := 0;
        DBMS_OUTPUT.PUT_LINE('=== Département ' || d.deptno || ' ===');

        OPEN c_dep(d.deptno);
        LOOP
            FETCH c_dep INTO v_ename, v_sal;
            EXIT WHEN c_dep%NOTFOUND;

            DBMS_OUTPUT.PUT_LINE('  - ' || v_ename || ' : ' || v_sal);
            v_total_dept := v_total_dept + NVL(v_sal, 0);
        END LOOP;

        IF c_dep%ROWCOUNT = 0 THEN
            DBMS_OUTPUT.PUT_LINE('Aucun employé dans ce département');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Total département ' || d.deptno || ' : ' || v_total_dept);
        END IF;

        CLOSE c_dep;
    END LOOP;
END;
/

-- Rôle du bloc (3.2.b) : réécrire la lecture du curseur paramétré avec un curseur FOR implicite.
-- Variables importantes : c_dep (curseur paramétré), r (enregistrement implicite).
DECLARE
    CURSOR c_dep(p_deptno NUMBER) IS
        SELECT ename, sal
        FROM   emp
        WHERE  deptno = p_deptno;

    v_total_dept NUMBER(12,2);
    v_nb_emp     NUMBER;
BEGIN
    FOR v_deptno IN (SELECT 10 AS deptno FROM dual UNION ALL
                     SELECT 20 FROM dual UNION ALL
                     SELECT 30 FROM dual UNION ALL
                     SELECT 40 FROM dual) LOOP
        v_total_dept := 0;
        v_nb_emp     := 0;
        DBMS_OUTPUT.PUT_LINE('=== Département ' || v_deptno.deptno || ' ===');

        FOR r IN c_dep(v_deptno.deptno) LOOP
            DBMS_OUTPUT.PUT_LINE('  - ' || r.ename || ' : ' || r.sal);
            v_total_dept := v_total_dept + NVL(r.sal, 0);
            v_nb_emp     := v_nb_emp + 1;
        END LOOP;

        IF v_nb_emp = 0 THEN
            DBMS_OUTPUT.PUT_LINE('Aucun employé dans ce département');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Total département ' || v_deptno.deptno || ' : ' || v_total_dept);
        END IF;
    END LOOP;
END;
/


/* ============================================================================
   PARTIE 4 : LES EXCEPTIONS
   ============================================================================ */

/*
Exercice 4.1
*/
-- Rôle du bloc : gérer les trois exceptions prédéfinies NO_DATA_FOUND, TOO_MANY_ROWS
-- et ZERO_DIVIDE dans une même section EXCEPTION.
-- Variables importantes : v_ename, v_ratio.
DECLARE
    v_ename emp.ename%TYPE;
    v_ratio NUMBER(10,2);
BEGIN
    -- Chemin 1 (actif) : employé inexistant -> NO_DATA_FOUND
    SELECT ename INTO v_ename FROM emp WHERE empno = 9999;

    -- Chemin 2 (pour tester TOO_MANY_ROWS, décommenter et commenter les autres) :
    -- SELECT ename INTO v_ename FROM emp WHERE deptno = 20;

    -- Chemin 3 (pour tester ZERO_DIVIDE, décommenter et commenter les autres) :
    -- SELECT sal / comm INTO v_ratio FROM emp WHERE empno = 7844;

    DBMS_OUTPUT.PUT_LINE('Résultat obtenu avec succès.');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Erreur NO_DATA_FOUND : aucune donnée trouvée pour la requête.');
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur TOO_MANY_ROWS : la requête SELECT INTO a renvoyé plusieurs lignes.');
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('Erreur ZERO_DIVIDE : tentative de division par zéro.');
END;
/

/*
Exercice 4.2
*/
-- Rôle du bloc (4.2.a) : lever une exception utilisateur si le salaire de l'employé 7900
-- est inférieur à 1500, et gérer NO_DATA_FOUND.
-- Variables importantes : ex_salaire_insuffisant, v_sal.
DECLARE
    ex_salaire_insuffisant EXCEPTION;
    v_sal emp.sal%TYPE;
BEGIN
    SELECT sal INTO v_sal FROM emp WHERE empno = 7900;

    IF v_sal < 1500 THEN
        RAISE ex_salaire_insuffisant;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Salaire acceptable : ' || v_sal);
EXCEPTION
    WHEN ex_salaire_insuffisant THEN
        DBMS_OUTPUT.PUT_LINE('Salaire inférieur au minimum acceptable : ' || v_sal);
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Employé 7900 introuvable.');
END;
/

-- Rôle du bloc (4.2.b & 4.2.c) : vérifier un plafond salarial avec RAISE_APPLICATION_ERROR
-- (-20001) et conserver WHEN OTHERS avec SQLCODE et SQLERRM.
-- Variables importantes : v_salaire (salaire à contrôler).
DECLARE
    v_salaire NUMBER := 12000;
BEGIN
    IF v_salaire > 10000 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Salaire dépasse le plafond autorisé.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Salaire dans la limite autorisée : ' || v_salaire);
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20001 THEN
            DBMS_OUTPUT.PUT_LINE('Erreur applicative interceptée : ' || SQLERRM);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Erreur inattendue [' || SQLCODE || '] : ' || SQLERRM);
        END IF;
END;
/


/* ============================================================================
   PARTIE 5 : PROCÉDURES, FONCTIONS ET SYNTHÈSE
   ============================================================================ */

/*
Exercice 5.1
*/
-- Rôle de la procédure : insérer un nouvel employé avec SYSDATE, afficher une confirmation et valider.
CREATE OR REPLACE PROCEDURE p_ajouter_emp(
    p_empno  IN emp.empno%TYPE,
    p_nom    IN emp.ename%TYPE,
    p_job    IN emp.job%TYPE,
    p_sal    IN emp.sal%TYPE,
    p_deptno IN emp.deptno%TYPE
) IS
BEGIN
    INSERT INTO emp (empno, ename, job, mgr, hiredate, sal, comm, deptno)
    VALUES (p_empno, p_nom, p_job, NULL, SYSDATE, p_sal, NULL, p_deptno);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Employé ' || p_empno || ' (' || p_nom || ') ajouté avec succès.');
END p_ajouter_emp;
/

-- Appel de p_ajouter_emp pour l'employé 9010
BEGIN
    p_ajouter_emp(9010, 'BENNANI', 'DEVELOPPEUR', 3100, 20);
END;
/

-- Rôle de la procédure : retourner nom, salaire et département d'un employé via paramètres OUT,
-- avec valeurs par défaut ('INCONNU', -1) en cas d'absence.
CREATE OR REPLACE PROCEDURE p_info_emp(
    p_id   IN  emp.empno%TYPE,
    p_nom  OUT emp.ename%TYPE,
    p_sal  OUT emp.sal%TYPE,
    p_dept OUT emp.deptno%TYPE
) IS
BEGIN
    SELECT ename, sal, deptno
    INTO   p_nom, p_sal, p_dept
    FROM   emp
    WHERE  empno = p_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_nom  := 'INCONNU';
        p_sal  := -1;
        p_dept := NULL;
END p_info_emp;
/

-- Appel de p_info_emp depuis un bloc anonyme pour 7788 puis 9999
DECLARE
    v_nom  emp.ename%TYPE;
    v_sal  emp.sal%TYPE;
    v_dept emp.deptno%TYPE;
BEGIN
    p_info_emp(7788, v_nom, v_sal, v_dept);
    DBMS_OUTPUT.PUT_LINE('7788 -> Nom : ' || v_nom || ' | Sal : ' || v_sal || ' | Dept : ' || v_dept);

    p_info_emp(9999, v_nom, v_sal, v_dept);
    DBMS_OUTPUT.PUT_LINE('9999 -> Nom : ' || v_nom || ' | Sal : ' || v_sal || ' | Dept : ' || NVL(TO_CHAR(v_dept), 'NULL'));
END;
/

-- Rôle de la fonction : calculer et renvoyer le salaire annuel (12 mois) à partir d'un salaire mensuel.
CREATE OR REPLACE FUNCTION f_salaire_annuel(
    p_mensuel IN NUMBER
) RETURN NUMBER IS
BEGIN
    RETURN p_mensuel * 12;
END f_salaire_annuel;
/

-- Appel de f_salaire_annuel depuis un bloc PL/SQL
BEGIN
    DBMS_OUTPUT.PUT_LINE('Salaire annuel pour 3000/mois : ' || f_salaire_annuel(3000));
END;
/

-- Appel de f_salaire_annuel depuis une requête SQL
SELECT ename, sal, f_salaire_annuel(sal) AS salaire_annuel
FROM   emp
ORDER BY salaire_annuel DESC;

/*
Exercice 5.2
*/
-- 1. Fonction f_categorie_salaire : classe un salaire en 'Bas', 'Moyen' ou 'Élevé' via CASE.
CREATE OR REPLACE FUNCTION f_categorie_salaire(
    p_sal IN NUMBER
) RETURN VARCHAR2 IS
BEGIN
    RETURN CASE
               WHEN p_sal < 2000 THEN 'Bas'
               WHEN p_sal < 4000 THEN 'Moyen'
               ELSE 'Élevé'
           END;
END f_categorie_salaire;
/

-- 2. Procédure p_augmentation_dept : applique un taux d'augmentation (0..20%) aux employés
-- d'un département, affiche le détail et la catégorie, met à jour EMP et gère les erreurs.
CREATE OR REPLACE PROCEDURE p_augmentation_dept(
    p_deptno IN  dept.deptno%TYPE,
    p_taux   IN  NUMBER,
    p_nb_maj OUT NUMBER
) IS
    e_taux_invalide EXCEPTION;

    CURSOR c_emp_dept(cp_deptno dept.deptno%TYPE) IS
        SELECT empno, ename, sal
        FROM   emp
        WHERE  deptno = cp_deptno
        FOR UPDATE;

    v_cat      VARCHAR2(20);
    v_nouv_sal emp.sal%TYPE;
BEGIN
    p_nb_maj := 0;

    -- Vérification de la validité du taux (entre 0 et 20 inclus)
    IF p_taux IS NULL OR p_taux < 0 OR p_taux > 20 THEN
        RAISE e_taux_invalide;
    END IF;

    -- Parcours des employés du département
    FOR r IN c_emp_dept(p_deptno) LOOP
        v_cat      := f_categorie_salaire(r.sal);
        v_nouv_sal := ROUND(r.sal * (1 + p_taux / 100), 2);

        DBMS_OUTPUT.PUT_LINE(
            'Employé : ' || r.ename ||
            ' | Catégorie : ' || v_cat ||
            ' | Ancien salaire : ' || r.sal ||
            ' | Nouveau salaire : ' || v_nouv_sal
        );

        UPDATE emp
        SET    sal = v_nouv_sal
        WHERE  CURRENT OF c_emp_dept;

        p_nb_maj := p_nb_maj + 1;
    END LOOP;

    -- Si aucune ligne n'a été trouvée (département vide ou inexistant)
    IF p_nb_maj = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Département vide ou inexistant.');
    END IF;

    COMMIT;
EXCEPTION
    WHEN e_taux_invalide THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Erreur : taux invalide (' || p_taux || '). Doit être compris entre 0 et 20.');
        RAISE;
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Erreur dans p_augmentation_dept : ' || SQLERRM);
        RAISE;
END p_augmentation_dept;
/

-- 3. Bloc d'appel testant les 3 situations demandées
DECLARE
    v_nb NUMBER;
BEGIN
    -- Cas 1 : département 30 avec taux de 7% (succès)
    DBMS_OUTPUT.PUT_LINE('>>> Test 1 : Dept 30, taux 7%');
    BEGIN
        p_augmentation_dept(30, 7, v_nb);
        DBMS_OUTPUT.PUT_LINE('Succès -> ' || v_nb || ' employé(s) mis à jour.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Échec Test 1 : ' || SQLERRM);
    END;

    -- Cas 2 : département 30 avec taux de 35% (taux invalide)
    DBMS_OUTPUT.PUT_LINE('>>> Test 2 : Dept 30, taux 35%');
    BEGIN
        p_augmentation_dept(30, 35, v_nb);
        DBMS_OUTPUT.PUT_LINE('Succès -> ' || v_nb || ' employé(s) mis à jour.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Refusé (taux invalide) : ' || SQLERRM);
    END;

    -- Cas 3 : département 40 avec taux de 5% (département vide)
    DBMS_OUTPUT.PUT_LINE('>>> Test 3 : Dept 40, taux 5%');
    BEGIN
        p_augmentation_dept(40, 5, v_nb);
        DBMS_OUTPUT.PUT_LINE('Succès -> ' || v_nb || ' employé(s) mis à jour.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Refusé (département vide/inexistant) : ' || SQLERRM);
    END;
END;
/

-- 4. Nettoyage des objets stockés (à exécuter si tu souhaites supprimer procédures et fonctions)
/*
DROP PROCEDURE p_ajouter_emp;
DROP PROCEDURE p_info_emp;
DROP PROCEDURE p_augmentation_dept;
DROP FUNCTION  f_salaire_annuel;
DROP FUNCTION  f_categorie_salaire;
*/