-- Somente para Supabase: visitante anônimo não acessa os dados; usuário logado acessa tudo

ALTER TABLE adversarios ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON adversarios FROM anon;
GRANT ALL ON adversarios TO authenticated, service_role;
CREATE POLICY adversarios_authenticated_all ON adversarios FOR ALL TO authenticated
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

ALTER TABLE competicoes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON competicoes FROM anon;
GRANT ALL ON competicoes TO authenticated, service_role;
CREATE POLICY competicoes_authenticated_all ON competicoes FOR ALL TO authenticated
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

ALTER TABLE jogadoras ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON jogadoras FROM anon;
GRANT ALL ON jogadoras TO authenticated, service_role;
CREATE POLICY jogadoras_authenticated_all ON jogadoras FOR ALL TO authenticated
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

ALTER TABLE partidas ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON partidas FROM anon;
GRANT ALL ON partidas TO authenticated, service_role;
CREATE POLICY partidas_authenticated_all ON partidas FOR ALL TO authenticated
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

ALTER TABLE participacoes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON participacoes FROM anon;
GRANT ALL ON participacoes TO authenticated, service_role;
CREATE POLICY participacoes_authenticated_all ON participacoes FOR ALL TO authenticated
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

ALTER TABLE escalacoes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON escalacoes FROM anon;
GRANT ALL ON escalacoes TO authenticated, service_role;
CREATE POLICY escalacoes_authenticated_all ON escalacoes FOR ALL TO authenticated
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

ALTER TABLE substituicoes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON substituicoes FROM anon;
GRANT ALL ON substituicoes TO authenticated, service_role;
CREATE POLICY substituicoes_authenticated_all ON substituicoes FOR ALL TO authenticated
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);
