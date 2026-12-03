# =============================================================================
# Odoo 19 Community + módulos Siteco — imagen de producción
# =============================================================================
# La publica el CI (.github/workflows/docker-image.yml) en
# ghcr.io/consultores-odoo-colombia/odoo19-ce. Solo entra lo que está en git
# (todo LGPL-3); los módulos OPL-1 de Imperio Real no se suben al repo.
#
# Sin secretos: las credenciales llegan por variables (ver docker-compose.yml).
# =============================================================================
FROM odoo:19.0-20261102

LABEL org.opencontainers.image.source="https://github.com/Consultores-Odoo-Colombia/siteco_odoo19_devel" \
      org.opencontainers.image.title="Siteco Odoo 19 CE"

USER root

# Dependencia de base_accounting_kit que no trae la imagen oficial.
RUN pip3 install --break-system-packages --no-cache-dir qifparse==0.5

COPY docker/odoo.conf /etc/odoo/odoo.conf

# Módulos propios del distribuidor: volumen `odoo-distribuidor` que monta
# siteco-soluciones. Existe en la imagen para que el volumen nazca con dueño odoo.
RUN mkdir -p /mnt/distribuidor-addons && chown odoo:odoo /mnt/distribuidor-addons

# No usar /mnt/extra-addons: es VOLUME en la imagen base y Compose conserva los
# volúmenes anónimos al recrear, así que una imagen nueva seguiría con módulos viejos.
COPY custom_addons /opt/siteco-addons

# Precompilar: el código es de root y Odoo (usuario odoo) no puede escribir los .pyc.
RUN python3 -m compileall -q /opt/siteco-addons > /dev/null

USER odoo
