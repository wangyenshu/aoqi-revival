// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.navigate
{
   import mmo.interfaces.IService;
   
   public interface INavigateService extends IService
   {
      
      function goToVip(param1:Boolean = false, param2:Function = null, param3:Function = null, param4:String = null) : void;
      
      function goToChargeForFriends() : void;
      
      function goToChargeAoCoin(param1:Boolean = false, param2:Function = null, param3:Function = null, param4:int = 1) : void;
      
      function goToDuoDuoCard() : void;
      
      function goToUrl(param1:String, param2:String, param3:int = 0, param4:String = "_blank") : void;
      
      function goToTwChargeUrl(param1:int) : void;
      
      function getRedirectUrl(param1:String, param2:Function) : void;
   }
}

