// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.ride
{
   import mmo.interfaces.IInitService;
   
   public interface IRideService extends IInitService
   {
      
      function ride(param1:int) : RideFailReason;
      
      function get ridingPetId() : int;
      
      function unRide() : void;
      
      function validateRide(param1:int) : RideFailReason;
      
      function canRidePetIds() : Array;
      
      function showUpgradePanel(param1:int) : void;
      
      function showHowToUseTeamRidePanel() : void;
      
      function getRideBuffId(param1:int) : int;
      
      function getRideBuffDes(param1:int) : String;
      
      function getRideCardId(param1:int, param2:int) : int;
      
      function getEndDate(param1:int) : Date;
      
      function getFlyType(param1:int) : int;
      
      function getRideInfo(param1:int) : RideInfo;
      
      function isRideFly(param1:String = null) : Boolean;
      
      function setUserRidePetV2Visible(param1:String, param2:Boolean) : void;
   }
}

