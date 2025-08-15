#!/bin/bash

PYTHON_REQUIREMENTS_FILE=requirements.txt
PYTHON_VERSION=python3.12

setup_env () {
  dir=$(basename "${CUR_MOL_VENV_DIR}")
  if [[ -d "${CUR_MOL_VENV_DIR}/.virtualenv" ]]
  then
    source ${CUR_MOL_VENV_DIR}/.virtualenv/${dir}/bin/activate
  else
    virtualenv -p `which ${PYTHON_VERSION}` "${CUR_MOL_VENV_DIR}"/.virtualenv/"${dir}" && source ${CUR_MOL_VENV_DIR}/.virtualenv/${dir}/bin/activate
    python -m pip install --upgrade pip
    python -m pip install -r "${CUR_MOL_VENV_DIR}"/${PYTHON_REQUIREMENTS_FILE}
  fi
}

update_requirements () {
  _python_requirements_file=$PYTHON_REQUIREMENTS_FILE
  PYTHON_REQUIREMENTS_FILE=requirements.update.txt
  rebuild_env
  PYTHON_REQUIREMENTS_FILE=$_python_requirements_file
  python -m pip freeze > "${CUR_MOL_VENV_DIR}"/$PYTHON_REQUIREMENTS_FILE
}

rebuild_env () {
  deactivate
  rm -rf "${CUR_MOL_VENV_DIR}"/.virtualenv
  setup_env
}

test_lint() {
  ansible-lint
  yamllint -c .yamllint .
  flake8
}

run_tests() {
  test_lint

  echo "Choisissez une distribution pour les tests Molecule :"
  echo "1) Ubuntu 22.04"
  echo "2) Ubuntu 24.04"
  echo "3) Rocky Linux 8"
  echo "4) Rocky Linux 9"
  echo "5) Toutes les distributions"
  echo "0) Annuler"

  read -p "Votre choix (0-5) : " choice

  case $choice in
    1)
      echo "Exécution des tests sur Ubuntu 22.04..."
      run_tests_on_distro ubuntu2204
      ;;
    2)
      echo "Exécution des tests sur Ubuntu 24.04..."
      run_tests_on_distro ubuntu2404
      ;;
    3)
      echo "Exécution des tests sur Rocky Linux 8..."
      run_tests_on_distro rocky8
      ;;
    4)
      echo "Exécution des tests sur Rocky Linux 9..."
      run_tests_on_distro rocky9
      ;;
    5)
      echo "Exécution des tests sur toutes les distributions..."
      run_tests_on_distro all
      ;;
    0)
      echo "Tests annulés."
      ;;
    *)
      echo "Choix non valide. Tests annulés."
      ;;
  esac
}

run_tests_on_distro() {
  if [ -z "$1" ]; then
    echo "Usage: run_tests_on_distro <distribution>"
    echo "Distributions disponibles: ubuntu2204, ubuntu2404, rocky8, rocky9, all"
    return 1
  fi

  # Mapping des distributions vers les noms de conteneurs Molecule
  case "$1" in
    ubuntu2204)
      platform_name="ubuntu-2204"
      ;;
    ubuntu2404)
      platform_name="ubuntu-2404"
      ;;
    rocky8)
      platform_name="rocky-8"
      ;;
    rocky9)
      platform_name="rocky-9"
      ;;
    all)
      platform_name="all"
      ;;
    *)
      echo "Distribution non supportée: $1"
      echo "Distributions disponibles: ubuntu2204, ubuntu2404, rocky8, rocky9, all"
      return 1
      ;;
  esac

  # Exécuter d'abord le linting
  echo "Exécution du linting..."
  test_lint
  if [ $? -ne 0 ]; then
    echo "Erreur de linting, arrêt des tests."
    return 1
  fi

  if [ "$1" = "all" ]; then
    echo "Exécution des tests sur toutes les distributions..."
    molecule test
  else
    echo "Exécution des tests sur $1..."
    molecule test -- --limit $platform_name
  fi
}

if [[ ! -f "venv.sh" ]]; then
  echo "Sourcing must be done in the base directory"
  return 1
fi

CUR_MOL_VENV_DIR=`pwd`
setup_env

echo "############################################################"
echo "Type 'deactivate' to quit venv"
echo "Type 'rebuild_env' to recreate your virtualenv"
echo "Type 'update_requirements' to update your requirements.txt"
echo "Type 'test_lint' to run the linters"
echo "Type 'run_tests' to run the tests"
echo "Type 'run_tests_on_distro <distro>' to run tests on a specific distribution"
echo "############################################################"
