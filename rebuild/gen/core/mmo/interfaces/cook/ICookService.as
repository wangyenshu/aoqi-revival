// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.cook
{
   import flash.display.Sprite;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.IService;
   
   public interface ICookService extends IService
   {
      
      function showMainPanel() : void;
      
      function showFarmCookBookPanel(param1:Sprite, param2:Function) : IDispose;
      
      function showStartCookingPanel(param1:int = 0) : void;
      
      function getCookBookDefines() : Vector.<ICookBookDefine>;
   }
}

