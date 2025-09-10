#!groovy

import jenkins.model.*
import hudson.security.*
import com.michelin.cio.hudson.plugins.rolestrategy.*

def instance = Jenkins.getInstance()

println("Configuring Role-Based Authorization Strategy...")

def strategy = new RoleBasedAuthorizationStrategy()

// Define global admin role with all permissions
def adminRole = new Role("admin", ".*", new HashSet<>(Permission.ALL))

// Add role to strategy
strategy.addRole(RoleBasedAuthorizationStrategy.GLOBAL, adminRole)

// Assign admin user from environment variable or default
def adminUser = System.getenv("JENKINS_ADMIN_USER") ?: "admin"
strategy.assignRole(RoleBasedAuthorizationStrategy.GLOBAL, adminRole, adminUser)

// Set the strategy as Jenkins' authorization strategy
instance.setAuthorizationStrategy(strategy)

// Enable Jenkins security realm as Hudson Private Security Realm
def hudsonRealm = new HudsonPrivateSecurityRealm(false)
def adminPass = System.getenv("JENKINS_ADMIN_PASS") ?: "admin123"
hudsonRealm.createAccount(adminUser, adminPass)
instance.setSecurityRealm(hudsonRealm)

instance.save()

println("Role-Based Authorization Strategy configured successfully.")
