# =====================================
# Configurable variables
# =====================================
ANSIBLE        = ansible-playbook
ENV           ?= bldr-dev                  # Default environment if not set
INVENTORY_DIR  = inventory
VARS_DIR       = vars
PLAYBOOK_DIR   = playbooks

# Inventory and vars files
INVENTORY      = $(INVENTORY_DIR)/$(ENV)/hosts.yml
EXTRA_VARS     = -e @$(VARS_DIR)/$(ENV).yml

# Playbooks in order
PLAYBOOK_COMMON       = $(PLAYBOOK_DIR)/01-common.yml
PLAYBOOK_CERTS        = $(PLAYBOOK_DIR)/02-certs.yml
PLAYBOOK_ETCD         = $(PLAYBOOK_DIR)/03-etcd.yml
PLAYBOOK_KUBE_MASTER  = $(PLAYBOOK_DIR)/04-kubernetes-master.yml
PLAYBOOK_KUBE_WORKER  = $(PLAYBOOK_DIR)/05-kubernetes-worker.yml
PLAYBOOK_NETWORKING   = $(PLAYBOOK_DIR)/06-networking.yml
PLAYBOOK_LB           = $(PLAYBOOK_DIR)/07-loadbalancer.yml

# =====================================
# Targets
# =====================================
.PHONY: all deploy common certs etcd master worker networking lb clean

all: deploy

deploy: common certs etcd master worker networking lb

common:
	$(ANSIBLE) -i $(INVENTORY) $(PLAYBOOK_COMMON) $(EXTRA_VARS)

certs:
	$(ANSIBLE) -i $(INVENTORY) $(PLAYBOOK_CERTS) $(EXTRA_VARS)

etcd:
	$(ANSIBLE) -i $(INVENTORY) $(PLAYBOOK_ETCD) $(EXTRA_VARS)

master:
	$(ANSIBLE) -i $(INVENTORY) $(PLAYBOOK_KUBE_MASTER) $(EXTRA_VARS)

worker:
	$(ANSIBLE) -i $(INVENTORY) $(PLAYBOOK_KUBE_WORKER) $(EXTRA_VARS)

networking:
	$(ANSIBLE) -i $(INVENTORY) $(PLAYBOOK_NETWORKING) $(EXTRA_VARS)

lb:
	$(ANSIBLE) -i $(INVENTORY) $(PLAYBOOK_LB) $(EXTRA_VARS)

clean:
	find . -name "*.retry" -delete
