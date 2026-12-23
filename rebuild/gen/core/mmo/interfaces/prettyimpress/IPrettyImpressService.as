// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IPrettyImpressService extends IInitService
   {
      
      function getImpressProxy(param1:PrettyImpressInfo = null, param2:Boolean = false, param3:Function = null, param4:String = "-1:-1:-1") : IPrettyImpressProxy;
      
      function getCompleteImpressProxy(param1:PrettyImpressInfo) : IPrettyImpressProxy;
      
      function getMyImpressUserInfo() : ImpressUserInfo;
      
      function getImpressUserInfoWithCb(param1:String, param2:Function, param3:Boolean, param4:String = null) : void;
      
      function openSetImpressPanel(param1:String = null) : void;
      
      function openFreeSetImpressPanel(param1:Function, param2:String = null) : void;
      
      function showRankPanel(param1:int = 0) : void;
      
      function getBarrageSprite(param1:Vector.<PrettyImpressInfo>, param2:Number, param3:Number, param4:Number, param5:Number) : Sprite;
      
      function showRecordPanel(param1:int = 0) : void;
      
      function checkHadNewRecommendImpression() : Boolean;
      
      function getSystemImpressIds() : Array;
      
      function getImpressTypeConfig(param1:int) : Object;
   }
}

