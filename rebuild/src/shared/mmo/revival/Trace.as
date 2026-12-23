// REVIVAL: not of the game. Tells the page the steps of a scene load (the page prints them in the
// console as "[aoqi boot] scene: …"), so that a scene that does not open shows where it stopped.
package mmo.revival
{
   import flash.external.ExternalInterface;
   import flash.utils.getQualifiedClassName;

   public class Trace
   {
      public static function log(msg:String) : void
      {
         try
         {
            if(ExternalInterface.available)
            {
               ExternalInterface.call("aoqiRevivalLog", "scene: " + msg);
            }
         }
         catch(e:Error)
         {
         }
      }

      public static function step(command:*, what:String = "step") : void
      {
         log(what + " " + getQualifiedClassName(command).replace(/^.*::/, ""));
      }
   }
}
