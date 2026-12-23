// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.headiconborder
{
   import flash.display.Sprite;
   import mmo.interfaces.IService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   
   public interface IHeadIconBorderService extends IService
   {
      
      function showMainPanel() : void;
      
      function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:Function = null) : Sprite;
      
      function getBorderIdByString(param1:String) : int;
      
      function getBorderIdByInfo(param1:AvatarInfo) : int;
      
      function getCurrentBorderId() : int;
   }
}

