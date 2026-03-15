"""Configuration loader that surfaces JSON-defined options as Python constants.

This module reads `config.json` (kept alongside this file) and exposes
variables with the same names as the previous `config.py`. It also provides
small helpers to map machine keys to human labels for UI rendering.
"""
from pathlib import Path
from typing import Dict, Any, List
import json

_CFG_PATH = Path(__file__).with_suffix('.json')
_RAW: Dict[str, Any] = {}
try:
    with _CFG_PATH.open('r', encoding='utf-8') as _f:
        _RAW = json.load(_f)
except Exception:
    _RAW = {}


def _list(key: str) -> List[str]:
    return list(_RAW.get(key) or [])


def _map(key: str) -> Dict[str, str]:
    return dict(_RAW.get(key) or {})


RESOURCE_TYPES = set(_list('resource_types'))
VISIBILITY = list(_map('visibility').keys())
COMMON_STATUS = _list('common_status')
ALLOWED_STATUS = dict(_RAW.get('allowed_status') or {})

PRIORITIZATION = _RAW.get('prioritization') or {}
PRIORITIZATION_DOMAIN_TYPES = _RAW.get('prioritization_domain_types') or {}

DOMAIN_CATEGORIES = _RAW.get('domain_categories') or {}
TECH_MEDIUMS = _list('tech_mediums')
HARDWARE_MEDIUMS = _list('hardware_mediums')
SCRIPT_MEDIUMS = _list('script_mediums')
GAME_MEDIUMS = _list('game_mediums')

CREATIVE_GENRES = _list('creative_genres')
EXPOSITORY_TOPICS = _list('expository_topics')

FIELD_DESCRIPTIONS = _RAW.get('field_descriptions') or {}


def human_label_for_visibility(key: str) -> str:
    return _map('visibility').get(key, key.title())


def human_label_for_status(key: str) -> str:
    # simple prettify fallback
    return str(key).replace('_', ' ').title()


__all__ = [
    'RESOURCE_TYPES', 'VISIBILITY', 'ALLOWED_STATUS', 'PRIORITIZATION',
    'PRIORITIZATION_DOMAIN_TYPES', 'DOMAIN_CATEGORIES', 'TECH_MEDIUMS',
    'HARDWARE_MEDIUMS', 'SCRIPT_MEDIUMS', 'GAME_MEDIUMS', 'CREATIVE_GENRES',
    'EXPOSITORY_TOPICS', 'FIELD_DESCRIPTIONS', 'human_label_for_visibility',
    'human_label_for_status'
]
