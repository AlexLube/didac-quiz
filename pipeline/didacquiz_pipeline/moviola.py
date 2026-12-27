"""Mazo propio de «La moviola»: un fotograma sin texto por película, con temáticas y pistas.

Género y calificación por edades salen de TMDB; el resto, de los datos ya descargados.
"""
from __future__ import annotations

from . import tmdb
from .wikidata import Film

ANIMATION, HORROR = 16, 27
FAMILY_CERTS = {"ES": {"A", "Ai", "APTA", "TP", "7", "7i"}, "US": {"G", "PG"}}


def certification_ok(data: dict) -> bool:
    """Solo se considera familiar si consta una calificación apta (España manda sobre EE. UU.)."""
    by_country = {r.get("iso_3166_1"): [d.get("certification") for d in r.get("release_dates") or []
                                        if d.get("certification")]
                  for r in (data.get("release_dates") or {}).get("results") or []}
    for country in ("ES", "US"):
        certs = by_country.get(country)
        if certs:
            return all(c in FAMILY_CERTS[country] for c in certs)
    return False


def tags_for(film: Film, data: dict) -> list[str]:
    genres = {g.get("id") for g in data.get("genres") or []}
    tags = ["all"]
    if 1980 <= film.year < 1990:
        tags.append("80s")
    if 1990 <= film.year < 2000:
        tags.append("90s")
    if "ES" in film.countries:
        tags.append("spain")
    if ANIMATION in genres:
        tags.append("animation")
    if HORROR in genres:
        tags.append("horror")
    if film.awards:
        tags.append("awards")
    if certification_ok(data) and HORROR not in genres:
        tags.append("family")
    return tags


def select_films(films: list[Film], limit: int) -> list[Film]:
    """Las más conocidas, asegurando hueco para cine español y premiado."""
    usable = sorted((f for f in films if (f.tmdb or {}).get("backdrops")), key=lambda f: -f.popularity)
    picked = {f.qid: f for f in usable[:limit]}
    for f in [f for f in usable if "ES" in f.countries or f.awards][:limit // 3]:
        picked[f.qid] = f
    return list(picked.values())


def build_cards(films: list[Film], store, limit: int = 600) -> list[dict]:
    auth = tmdb._auth()
    if not auth:
        raise RuntimeError("Falta TMDB_TOKEN: sin él no se puede generar el mazo")
    headers, base = auth
    cards, failed = [], 0
    for f in select_films(films, limit):
        movie_id = f.tmdb.get("id")
        data = tmdb._get(f"{tmdb.API}/movie/{movie_id}", headers,
                         {**base, "append_to_response": "release_dates"}) or {}
        try:
            image = store.mirror_image(tmdb.image_url(f.tmdb["backdrops"][0]))
        except Exception as e:  # noqa: BLE001 - sin imagen no hay carta
            failed += 1
            print(f"  aviso: {f.title_es}: {e}")
            continue
        hints = {"director": ", ".join(p.name for p in f.directors[:2]),
                 "cast": ", ".join(p.name for p in f.cast[:3])}
        if f.soundtrack:
            try:
                key = f"deezer:{f.soundtrack['track_id']}"
                track = f.soundtrack["track_id"]
                hints["audio"] = store.mirror_clip(lambda t=track: tmdb.deezer_preview(t), 0, key=key)
            except Exception as e:  # noqa: BLE001 - la carta vale sin música
                print(f"  aviso (música) {f.title_es}: {e}")
        videos = f.tmdb.get("videos") or []
        cards.append({
            "qid": f.qid, "image_url": image, "attribution": "Imagen: TMDB (themoviedb.org)",
            "title": {"es": f.title_es, "en": f.title_en}, "year": f.year,
            "tags": tags_for(f, data), "hints": {k: v for k, v in hints.items() if v},
            "trailer": {"youtube": videos[0]["key"], "start": 20, "end": 45} if videos else None,
        })
    print(f"  mazo: {len(cards)} cartas ({failed} sin imagen)")
    return cards
