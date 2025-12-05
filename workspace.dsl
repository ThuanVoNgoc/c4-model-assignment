workspace "Bookstore System" "Documentation for the Bookstore System using C4 Model" {

    model {
        # Actors (Users)
        publicUser = person "Public User" "A user exploring books."
        authorizedUser = person "Authorized User" "A registered user looking to buy books."
        internalUser = person "Internal User" "An administrator managing the bookstore."

        # External Systems
        idProvider = softwareSystem "Identity Provider System" "External system for authorization purposes." "External System"
        publisherSystem = softwareSystem "Publisher System" "External system providing published book details." "External System"
        shippingService = softwareSystem "Shipping Service" "3rd party service handling book delivery." "External System"

        # Bookstore System (System Scope)
        bookstoreSystem = softwareSystem "Bookstore System" "Allows users to interact with book records." {

            # Level 2: Containers
            frontStoreApp = container "Front-store Application" "Provide functionalities to public and authorized users." "JavaScript & ReactJS" "Web Browser"
            backOfficeApp = container "Back-office Application" "Provide administration functionalities to internal users." "JavaScript & ReactJS" "Web Browser"

            searchApi = container "Search API" "Allows authorized users to search books." "Go"
            publicWebApi = container "Public Web API" "Allows public users to search books information." "Go"
            
            # Container containing Components (Level 3 Scope)
            adminWebApi = container "Admin Web API" "Allows internal users to manage books and purchases." "Go" {
                # Level 3: Components
                bookService = component "Book Service" "Allow administrating book details." "Go Service"
                authorizer = component "Authorizer" "Authorize internal users using Identity Provider." "Go Service"
                eventPublisher = component "Book Events Publisher" "Publish book-related events." "Go Service"
            }

            searchDb = container "Search Database" "Stores book searchable data." "Elasticsearch" "Database"
            bookstoreDb = container "Bookstore Database" "Stores the data." "PostgreSQL" "Database"
            
            bookEventSystem = container "Book Event System" "Handles book published events." "Apache Kafka 3.0" "Queue"
            
            searchConsumer = container "Book Search Event Consumer" "Handle book update events and write to Search Database." "Go"
            publisherUpdater = container "Publisher Recurrent Updater" "Listen to external events and update data." "Go"

            # -----------------------------------------
            # Relationships - Level 2 (Container Interactions)
            # -----------------------------------------
            
            # Front-store interactions
            publicUser -> frontStoreApp "Uses"
            authorizedUser -> frontStoreApp "Uses"
            frontStoreApp -> publicWebApi "Search books using HTTPS" "JSON/HTTPS"
            frontStoreApp -> searchApi "Search books and place order using HTTPS" "JSON/HTTPS"

            # Back-office interactions
            internalUser -> backOfficeApp "Uses"
            backOfficeApp -> adminWebApi "Administrate books and purchases using HTTPS" "JSON/HTTPS"

            # Search API logic
            searchApi -> idProvider "Authorizes user requests" "HTTPS"
            searchApi -> searchDb "Gets book information"

            # Public Web API logic
            publicWebApi -> bookstoreDb "Read/Write data" "SQL/TCP"

            # Admin Web API logic (Relationships from Container level perspective)
            adminWebApi -> idProvider "Authorized by" "HTTPS"
            adminWebApi -> bookstoreDb "Read/Write data" "SQL/TCP"
            
            # Book Event Logic
            adminWebApi -> bookEventSystem "Publish book events"
            bookEventSystem -> searchConsumer "Forward book published event"
            searchConsumer -> searchDb "Write book updates"

            # Publisher Updater Logic
            publisherUpdater -> publisherSystem "Listens to external events"
            publisherUpdater -> adminWebApi "Updates data changes" "JSON/HTTPS"
            
            # -----------------------------------------
            # Relationships - Level 3 (Component Interactions inside Admin Web API)
            # -----------------------------------------
            backOfficeApp -> bookService "Calls to manage books" "JSON/HTTPS"
            
            bookService -> bookstoreDb "Reads/Writes book details" "SQL/TCP"
            
            authorizer -> idProvider "Authorizes internal users" "HTTPS"
            
            bookService -> eventPublisher "Triggers event publishing"
            eventPublisher -> bookEventSystem "Publishes book-related events"
        }

        # ---------------------------------------------------------------------
        # Relationships - Level 1 (Context Interactions)
        # ---------------------------------------------------------------------
        publicUser -> bookstoreSystem "Interacts with"
        authorizedUser -> bookstoreSystem "Interacts with"
        internalUser -> bookstoreSystem "Interacts with"
        
        bookstoreSystem -> idProvider "Uses for authorization"
        bookstoreSystem -> publisherSystem "Collects published book details"
        bookstoreSystem -> shippingService "Connects for book delivery"
    }

    views {
        # Level 1
        systemContext bookstoreSystem "Level-1-SystemContext" {
            include *
            autoLayout
        }

        # Level 2
        container bookstoreSystem "Level-2-Containers" {
            include *
            autoLayout
        }

        # Level 3
        component adminWebApi "Level-3-Components" {
            include *
            autoLayout
        }
        
        # Styles configuration
        styles {
            element "Person" {
                shape Person
                background #08427b
                color #ffffff
            }
            element "Software System" {
                background #1168bd
                color #ffffff
            }
            element "External System" {
                background #999999
                color #ffffff
            }
            element "Container" {
                background #438dd5
                color #ffffff
            }
            element "Web Browser" {
                shape WebBrowser
            }
            element "Database" {
                shape Cylinder
                background #2f95c7
            }
            element "Queue" {
                shape Pipe
                background #2f95c7
            }
            element "Component" {
                background #85bbf0
                color #000000
            }
        }
    }
}