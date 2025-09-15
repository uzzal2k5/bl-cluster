#!groovy

import jenkins.model.*
import hudson.security.*

def instance = Jenkins.getInstance()

println "--> creating default admin user"
def passwordFile = new File("/run/secrets/jenkins_admin_password")
def adminPassword = passwordFile.text.trim()

def hudsonRealm = new HudsonPrivateSecurityRealm(false)
hudsonRealm.createAccount("admin",adminPassword)
instance.setSecurityRealm(hudsonRealm)
instance.save()
