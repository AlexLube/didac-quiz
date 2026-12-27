from didacquiz_pipeline.moviola import certification_ok, tags_for
from didacquiz_pipeline.wikidata import Film


def _cert(country, cert):
    return {"release_dates": {"results": [{"iso_3166_1": country, "release_dates": [{"certification": cert}]}]}}


def test_familiar_solo_con_calificacion_apta():
    assert certification_ok(_cert("ES", "A"))
    assert certification_ok(_cert("US", "PG"))
    assert not certification_ok(_cert("ES", "16"))
    assert not certification_ok({})


def test_temas():
    f = Film(qid="Q1", title_es="x", title_en="x", year=1985, popularity=1, countries=["ES"])
    data = {"genres": [{"id": 16}], **_cert("ES", "A")}
    assert set(tags_for(f, data)) == {"all", "80s", "spain", "animation", "family"}
