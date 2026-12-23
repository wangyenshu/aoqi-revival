// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.superstar
{
   import mmo.interfaces.IInitService;
   
   public interface ISuperStarService extends IInitService
   {
      
      function showSuperStarPanel() : void;
      
      function showFlowerWorkShop(param1:String = null) : void;
      
      function showFlowerWorkShopDirectly(param1:String = null) : void;
      
      function getUserFlowersInfo(param1:String, param2:Function) : void;
      
      function showFlowerInfoPanel(param1:String = null) : void;
      
      function showMyFlowerRecordsPanel() : void;
      
      function showFlowerCheckPanel(param1:FlowerRecord) : void;
      
      function showFlowerRankPanel() : void;
      
      function getNewReceiveFlowerCount(param1:Function) : void;
      
      function showFlowerScreenEffect(param1:int, param2:String, param3:String, param4:Boolean = false) : void;
      
      function playSendEffectMovie(param1:Function) : void;
      
      function showSendFlowerPanel(param1:int, param2:String, param3:Boolean, param4:Function) : void;
      
      function getFlowerChatChannelType(param1:int) : int;
      
      function sendFlower(param1:String, param2:int, param3:int, param4:String) : void;
   }
}

