// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.extraactivity
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IExtraActivityService extends IInitService
   {
      
      function isOpen(param1:String) : Boolean;
      
      function addExtraLabel(param1:Sprite, param2:String, param3:Function, param4:Boolean = true, param5:Number = 0, param6:Number = 0, param7:Number = 1) : void;
      
      function modifyParams(param1:String, param2:IExtraActivityModel) : void;
   }
}

