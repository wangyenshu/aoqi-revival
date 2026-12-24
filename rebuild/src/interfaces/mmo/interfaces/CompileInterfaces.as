// REBUILT: names every interface so the compiler keeps it in library/interfaces.swf.
package mmo.interfaces
{
   import mmo.interfaces.login.ILoginService;
   import mmo.revival.ActivityInteract;
   import mmo.revival.CoreClasses;

   public class CompileInterfaces
   {
      /** Never called: it names the classes of the lost libraries taken from the live ones
       *  (rebuild/gen/core) so the compiler keeps them, without running their static code. */
      private static function keep() : void
      {
         var all:Array = CoreClasses.ALL;
         // our own helpers the rebuilt modules name (the scene script service's activity stand-in)
         var own:Array = [ActivityInteract];
      }

      public static function compileMe() : void
      {
         var a:ILoginService = null;
         var b:IInitService = null;
         var c:IDownloadInitService = null;
      }
   }
}
