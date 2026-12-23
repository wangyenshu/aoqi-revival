// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.vipgift
{
   import mmo.interfaces.IInitService;
   
   public interface IVipGiftService extends IInitService
   {
      
      function show() : void;
      
      function dismiss() : void;
      
      function getNumOfAvailableGift(param1:int) : int;
      
      function getMonthlyGift(param1:Function, param2:Object = null) : void;
      
      function getWeeklyGift(param1:Function, param2:Object = null) : void;
      
      function getDailyGift(param1:Function) : void;
      
      function getShouChongGift(param1:int, param2:Function) : void;
      
      function getFreeHolyPetGift(param1:int, param2:Function) : void;
      
      function getcanGetGift() : Boolean;
      
      function gethasGetGift() : Boolean;
      
      function getVip3GiftInfo(param1:Function) : void;
      
      function onGetVip3MonthGiftBag(param1:Function = null) : void;
      
      function getIsHasVipChargeKeyGift(param1:int) : int;
      
      function getVipChargeKeyGift(param1:int, param2:Function = null) : void;
      
      function showVipGiftBagPanel() : void;
   }
}

