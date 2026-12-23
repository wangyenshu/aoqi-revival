// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fly
{
   import mmo.interfaces.IInitService;
   
   public interface IFlyService extends IInitService
   {
      
      function fly() : void;
      
      function land(param1:Boolean = false) : void;
      
      function isFlying(param1:String = null, param2:Boolean = true) : Boolean;
      
      function banFly(param1:String = null) : void;
      
      function cancelBan() : void;
      
      function isWearingFlySuit() : Boolean;
      
      function getWearingFlyClothesId() : int;
      
      function getWearingFlyClothesType() : int;
      
      function get limitFlyScene() : Array;
      
      function showHowToFlyPanel() : void;
   }
}

