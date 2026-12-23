// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.peticon
{
   import flash.events.Event;
   
   public class PetIconEvent extends Event
   {
      
      public static const ON_ICON_LOADED:String = "ON_ICON_LOADED";
      
      public static const FAIL_LOAD_ICON:String = "FAIL_LOAD_ICON";
      
      public static const ON_BG_LOADED:String = "ON_BG_LOADED";
      
      private var _faceId:int;
      
      private var _type:int;
      
      public function PetIconEvent(param1:String, param2:int, param3:int)
      {
         super(param1);
         this._faceId = param2;
         this._type = param3;
      }
      
      public function get faceId() : int
      {
         return this._faceId;
      }
      
      public function get iconType() : int
      {
         return this._type;
      }
   }
}

