// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterface
{
   import flash.display.Sprite;
   import mmo.interfaces.house.IHouseDecorator;
   
   public interface IHouseInterfaceService extends IHouseDecorator
   {
      
      function getChallengeTime() : int;
      
      function getChallengeBuddyArray() : Array;
      
      function preDecorate_npc() : void;
      
      function set editable(param1:Boolean) : void;
      
      function get storage() : Sprite;
      
      function moveStorageBar(param1:Boolean) : void;
   }
}

