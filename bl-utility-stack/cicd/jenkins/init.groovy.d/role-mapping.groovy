import jenkins.model.*
import hudson.security.*
import com.michelin.cio.hudson.plugins.rolestrategy.*

def instance = Jenkins.getInstance()
def strategy = new RoleBasedAuthorizationStrategy()

// Define some roles with permissions
def adminPerms = new HashSet<>(Permission.ALL)
def devPerms = new HashSet<>([
        hudson.model.Hudson.Read,
        hudson.model.Item.Build,
        hudson.model.Item.Read
])

def adminRole = new Role("admin", ".*", adminPerms)
def developerRole = new Role("developer", ".*", devPerms)

strategy.addRole(RoleBasedAuthorizationStrategy.GLOBAL, adminRole)
strategy.addRole(RoleBasedAuthorizationStrategy.GLOBAL, developerRole)

// Example: Map Keycloak groups to Jenkins roles
def keycloakToJenkinsGroupMap = [
        "keycloak-admin-group": "admin",
        "keycloak-dev-group": "developer"
]

// This is a simplistic example: in reality, you need to hook into user login event to
// read groups from the authentication token and assign roles accordingly.

// For demo, statically assign roles to sample users
strategy.assignRole(RoleBasedAuthorizationStrategy.GLOBAL, adminRole, "alice")   // user 'alice' is admin
strategy.assignRole(RoleBasedAuthorizationStrategy.GLOBAL, developerRole, "bob") // user 'bob' is developer

instance.setAuthorizationStrategy(strategy)
instance.save()
