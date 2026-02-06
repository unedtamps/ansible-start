#!/bin/bash

ssh-copy-id -i ./.ssh/ansible_key.pub node1@192.168.1.16
ssh-copy-id -i ./.ssh/ansible_key.pub node2@192.168.1.17
ssh-copy-id -i ./.ssh/ansible_key.pub node3@192.168.1.18
ssh-copy-id -i ./.ssh/ansible_key.pub node4@192.168.1.19
ssh-copy-id -i ./.ssh/ansible_key.pub node5@192.168.1.20
ssh-copy-id -i ./.ssh/ansible_key.pub node6@192.168.1.21
