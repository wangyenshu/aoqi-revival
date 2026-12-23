// REBUILT: the 2014 login service's interface. The 2014 loader (loader.swf?20140930,
// LoaderContainer.loadLoginService) asks the container for it and calls startPlay().
package mmo.interfaces.login
{
   import mmo.interfaces.IService;

   public interface ILoginService extends IService
   {
      function startPlay() : void;
   }
}
