// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.userdata
{
   import mmo.interfaces.IInitService;
   
   public interface IUserDataService extends IInitService
   {
      
      function getHistoryMaxBattlePower() : int;
      
      function getDiamondTotalExchangeCount() : int;
      
      function getRegisterDate() : Date;
      
      function getRegisterNum() : Number;
   }
}

