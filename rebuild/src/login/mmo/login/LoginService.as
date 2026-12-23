// REBUILT: the 2014 login service (login/loginservice.swf?140929 is lost). The 2014 loader asks
// for it once the libraries are in and calls startPlay(); it shows the start screen, logs in to
// the game server (the page's own game, 单机模式) and starts the game.
package mmo.login
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.login.ILoginService;
   import mmo.loader.LoaderContainer;

   public class LoginService extends EventDispatcher implements ILoginService
   {
      private var screen:LoginScreen;

      public function LoginService()
      {
         super();
      }

      public function startPlay() : void
      {
         if(this.screen == null)
         {
            this.screen = new LoginScreen();
         }
         LoaderContainer.instance.addChild(this.screen);
      }
   }
}
