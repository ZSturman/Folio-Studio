"""Compatibility shim: expose Wizard through old module path.

This file keeps import paths working for existing scripts that import
``O.Wizard`` or run ``O.py`` directly. The actual implementation lives in
``wizard.py`` and helpers in ``o_helpers.py``.
"""

from .wizard import Wizard


__all__ = ["Wizard"]


if __name__ == "__main__":
    Wizard().mainloop()