// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.model
{
   import flash.events.IEventDispatcher;
   
   public interface IPcv4Model extends IEventDispatcher
   {
      
      function getPetBehalves() : Vector.<Pcv4Behalf>;
      
      function getPsychicsBehalves() : Vector.<Pcv4Behalf>;
      
      function hasGotPet(param1:int) : Boolean;
      
      function isHotPet(param1:int) : Boolean;
      
      function hasInited() : Boolean;
      
      function getSummaryNum() : int;
   }
}

