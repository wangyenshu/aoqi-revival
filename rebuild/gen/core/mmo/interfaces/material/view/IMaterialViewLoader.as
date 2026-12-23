// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.view
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IService;
   import mmo.interfaces.material.MaterialViewContainer;
   
   public interface IMaterialViewLoader extends IService
   {
      
      function getView(param1:int, param2:int, param3:int = 0, param4:int = 0, param5:Function = null) : MaterialViewContainer;
      
      function setView(param1:Sprite, param2:int, param3:int, param4:ApplicationDomain = null, param5:Object = null) : void;
   }
}

