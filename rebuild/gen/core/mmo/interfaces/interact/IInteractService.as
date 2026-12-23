// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interact
{
   import mmo.interfaces.IInitService;
   import mmo.loader.loadingsprite.ILoadingSprite;
   
   public interface IInteractService extends IInitService
   {
      
      function initInteract(param1:ILoadingSprite) : void;
      
      function isFirstEnterScene() : Boolean;
      
      function hasLoadSceneExt() : Boolean;
   }
}

