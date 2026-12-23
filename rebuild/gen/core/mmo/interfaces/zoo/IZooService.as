// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.zoo
{
   import flash.display.Sprite;
   import mmo.interfaces.IService;
   
   public interface IZooService extends IService
   {
      
      function showTips(param1:String, param2:Function = null) : void;
      
      function showConfirmTips(param1:String, param2:Function = null) : void;
      
      function loadIcon(param1:int, param2:int, param3:Number, param4:Number) : Sprite;
      
      function loadIconComplete(param1:int, param2:int, param3:Function) : void;
      
      function showExperincePanel(param1:int, param2:int, param3:int) : void;
      
      function showTooManyTips(param1:String, param2:Function = null) : void;
   }
}

