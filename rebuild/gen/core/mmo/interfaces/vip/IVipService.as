// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.vip
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IVipService extends IInitService
   {
      
      function isVip() : Boolean;
      
      function isRmbVip() : Boolean;
      
      function isYearVip() : Boolean;
      
      function isExperienceVip() : Boolean;
      
      function get myVipInfo() : VipInfo;
      
      function get myVipLevel() : int;
      
      function get myVipType() : int;
      
      function get myVipScore() : int;
      
      function get myVipDetail() : int;
      
      function getVipType(param1:*) : int;
      
      function getMyVipEndDate() : Date;
      
      function getMyVipLeftDays() : int;
      
      function showMyVipConsumeLog() : void;
      
      function viewOtherVipInfo(param1:String) : void;
      
      function gotoBecomeVip() : void;
      
      function getShouChongActData() : Object;
      
      function setShouChongActData(param1:Object) : void;
      
      function isShowShouChongPanel() : Boolean;
      
      function dealShowShouChongPanel() : void;
      
      function handleExperienceVipYunYing(param1:Sprite = null) : Boolean;
      
      function get isBaixingHuiyuan() : Boolean;
      
      function get baiXingLevel() : int;
      
      function get baixingScore() : int;
      
      function get curBaixingTitleName() : String;
      
      function get curBaixingTitleIdx() : int;
      
      function get nextBaixingTitleNeedScore() : int;
      
      function get baixingTitleConfigArr() : Array;
      
      function try2GetBaixingInfo(param1:Function) : void;
      
      function isVipAnniversaryNow() : Boolean;
      
      function getVipAnniversaryDayString() : String;
      
      function isVipWarehouseActOpenNow() : Boolean;
      
      function getVipWarehouseActOpenDayString() : String;
      
      function toBeBaixing() : void;
      
      function get isExperienceBaixing() : Boolean;
      
      function get curExperienceBaixingLv() : int;
      
      function getVipPrivilegeUseTimesSwim() : int;
      
      function getVipPrivilegeUseTimesOnePiece() : int;
      
      function getVipPrivilegeUseTimesBean() : int;
      
      function getVipPrivilegeUseTimesBattle() : int;
   }
}

