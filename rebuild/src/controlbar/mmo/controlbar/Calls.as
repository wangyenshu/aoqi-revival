// REBUILT: how the 2014 interface calls the game's services: each call waits for its service
// (its module is downloaded first) and an error is told to the page's console
// ("[aoqi boot] hud: …") instead of stopping the interface.
package mmo.controlbar
{
   import flash.external.ExternalInterface;
   import mmo.interfaces.ServiceContainer;

   public class Calls
   {
      public static function log(msg:String) : void
      {
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("aoqiRevivalLog", "hud: " + msg);
            }
         }
         catch(e:Error)
         {
         }
      }

      /** Calls fn(service) once the service (an interface class or a service id) is there. */
      public static function svc(id:*, fn:Function, what:String = "") : void
      {
         try
         {
            ServiceContainer.tryGetService(id, function(s:*, p:Object = null):void
            {
               if(s == null)
               {
                  log((what || String(id)) + ": the service is not there");
                  return;
               }
               try
               {
                  fn(s);
               }
               catch(e:Error)
               {
                  log((what || String(id)) + ": " + e.message);
               }
            });
         }
         catch(e2:Error)
         {
            log((what || String(id)) + ": " + e2.message);
         }
      }

      /** The service if it is there already, else null (no download). */
      public static function now(id:*) : *
      {
         try
         {
            return ServiceContainer.getService(id);
         }
         catch(e:Error)
         {
         }
         return null;
      }
   }
}
