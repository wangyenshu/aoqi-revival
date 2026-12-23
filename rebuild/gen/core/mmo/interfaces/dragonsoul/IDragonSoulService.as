// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragonsoul
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IDragonSoulService extends IInitService
   {
      
      function getMySoulPower() : int;
      
      function showDragonSoulInfo(param1:String = null) : void;
      
      function showNoticePanel() : void;
      
      function getDragonSoulInfoTipPanel(param1:String = null) : Sprite;
   }
}

