// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.usercard
{
   import mmo.interfaces.IService;
   
   public interface IUserCardService extends IService
   {
      
      function showUserCardByUsername(param1:String = "", param2:String = "0#1#2#5#9#11") : void;
      
      function showUserCardByNickname(param1:String, param2:String = "0#1#2#5#9#11") : void;
      
      function closeUserCard() : void;
      
      function showArenaDefendFormationPanel(param1:String, param2:int = 1, param3:int = -1) : void;
      
      function showSelfUserCardWithExt(param1:String) : void;
   }
}

