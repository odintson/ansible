# Домашнее задание к занятию "`Ansible`" - `Толмачев Антон`

### Задание 1

1. Скачать архив Apache-kafka
- name: Скачать и распаковать архив Apache Kafka
  hosts: k8s-node-1
  become: true

  vars:
    kafka_version: "4.4.0"
    kafka_url: "https://downloads.apache.org/kafka/{{ kafka_version }}/kafka_2.13-{{ kafka_version }}.tgz"
    dest_dir: "/opt/kafka"
    archive_path: "/tmp/kafka_{{ kafka_version }}.tgz"

  tasks:
    - name: Создать каталог для распаковки
      ansible.builtin.file:
        path: "{{ dest_dir }}"
        state: directory
        mode: "0755"

    - name: Скачать архив Kafka
      ansible.builtin.get_url:
        url: "{{ kafka_url }}"
        dest: "{{ archive_path }}"
        mode: "0644"

    - name: Распаковать архив
      ansible.builtin.unarchive:
        src: "{{ archive_path }}"
        dest: "{{ dest_dir }}"
        remote_src: true
        creates: "{{ dest_dir }}/kafka_2.13-{{ kafka_version }}"

Скриншот - 1 к заданию 1   ![alt text](https://github.com/odintson/ansible/tree/main/img/apache-kafka.jpg)

2. Установить tuned

---
- name: Установить и включить tuned
  hosts: k8s-node-3
  become: true

  tasks:
    - name: Установить пакет tuned из стандартного репозитория
      ansible.builtin.package:
        name: tuned
        state: present

    - name: Запустить tuned и добавить в автозагрузку
      ansible.builtin.systemd:
        name: tuned
        state: started
        enabled: true
        daemon_reload: true
Скриншот - 2 к заданию 2 ![alt text]((https://github.com/odintson/ansible/tree/main/img/tuned.jpg)

3. Изменить приветствие системы (motd) при входе на любое другое
---
- name: Изменить приветствие системы (MOTD)
  hosts: all
  become: true

  vars:
    motd_message: |
      Добро пожаловать на сервер!
      Этот хост управляется Ansible.
      Приятной работы!

  tasks:
    - name: Записать новое приветствие в /etc/motd
      ansible.builtin.copy:
        content: "{{ motd_message }}"
        dest: /etc/motd
        mode: "0644"
        owner: root
        group: root
![alt text](https://github.com/odintson/ansible/tree/main/img/motd-noip.jpg)

### Задание 2
4.В качестве приветствия он должен установить IP-адрес и hostname управляемого хоста

---
- name: Изменить приветствие системы (MOTD) с IP и hostname
  hosts: all
  become: true
  gather_facts: true

  vars:
    motd_message: |
      Добро пожаловать на хост {{ ansible_hostname }}!
      IP-адрес: {{ ansible_default_ipv4.address | default(ansible_all_ipv4_addresses[0] | default('не определён')) }}
      Хорошего дня, системный администратор!

  tasks:
    - name: Записать новое приветствие в /etc/motd
      ansible.builtin.copy:
        content: "{{ motd_message }}"
        dest: /etc/motd
        mode: "0644"
        owner: root
        group: root
![alt text](https://github.com/odintson/ansible/tree/main/img/motd-ip.jpg)

### Задиние 3
5.Создайте плейбук, который будет включать в себя одну, созданную вами роль

https://github.com/odintson/ansible/blob/main/ansible/playbook.yml
https://github.com/odintson/ansible/tree/main/ansible/roles/apache_host_info

![alt text](https://github.com/odintson/ansible/tree/main/img/apache-role.jpg)

