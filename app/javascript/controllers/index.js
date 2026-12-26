// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { lazyLoadControllersFrom } from "@hotwired/stimulus-loading"
import SessionFormController from 'controllers/session_form_controller';
application.register('session-form', SessionFormController);
import CalendarController from "controllers/calendar_controller"
application.register("calendar", CalendarController)
import AdminSidebarController from "controllers/admin_sidebar_controller"
application.register("admin-sidebar", AdminSidebarController)
import RegistrationsFormController from "controllers/registrations_form_controller"
application.register("registrations-form", RegistrationsFormController)
import SelectController from "controllers/select_controller"
application.register("select", SelectController)
import TabsController from "controllers/tabs_controller"
application.register("tabs", TabsController)
import FlashController from "controllers/flash_controller"
application.register("flash", FlashController)
// Les autres contrôleurs ne sont chargés que sur les pages qui les utilisent.
lazyLoadControllersFrom("controllers", application)
