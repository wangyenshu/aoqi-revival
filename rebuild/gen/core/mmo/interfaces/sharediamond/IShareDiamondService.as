// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.sharediamond
{
   import mmo.interfaces.IInitService;
   
   public interface IShareDiamondService extends IInitService
   {
      
      function showShareWithFriendPanel() : void;
      
      function showShareWithAllPanel() : void;
      
      function getPack(param1:Number, param2:int, param3:String) : void;
      
      function showMainPanel() : void;
      
      function showDaTianShi() : void;
   }
}

