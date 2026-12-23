// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.petbadge.PetBadgeConst;
   
   public class PetBadgeSlot
   {
      
      private var _jobId:int;
      
      private var _jobLevel:int;
      
      private var _exclusiveId:int;
      
      private var _isActivateExclusive:Boolean;
      
      public function PetBadgeSlot(param1:int, param2:int, param3:int, param4:Boolean)
      {
         super();
         this._jobId = param1;
         this._jobLevel = param2;
         this._exclusiveId = param3;
         this._isActivateExclusive = param4;
      }
      
      public static function parseServerInfo(param1:String) : PetBadgeSlot
      {
         var _loc8_:String = null;
         if(StringUtil.isNullOrEmpty(param1))
         {
            throw new Error("Invalid PetBadgeSlot defineStr: " + param1);
         }
         var _loc2_:Array = param1.split("#");
         var _loc3_:String = _loc2_[0];
         var _loc4_:int = parseInt(_loc3_.split(":")[0]);
         var _loc5_:int = parseInt(_loc3_.split(":")[1]);
         var _loc6_:int = PetBadgeConst.ID_NULL;
         var _loc7_:Boolean = false;
         if(_loc2_.length > 1)
         {
            _loc8_ = _loc2_[1];
            _loc6_ = parseInt(_loc8_.split(":")[0]);
            _loc7_ = parseInt(_loc8_.split(":")[1]) > 0;
         }
         return new PetBadgeSlot(_loc4_,_loc5_,_loc6_,_loc7_);
      }
      
      public function get jobId() : int
      {
         return this._jobId;
      }
      
      public function get jobLevel() : int
      {
         return this._jobLevel;
      }
      
      public function get exclusiveId() : int
      {
         return this._exclusiveId;
      }
      
      public function get isActivateExclusive() : Boolean
      {
         return this._isActivateExclusive;
      }
      
      public function getId(param1:int) : int
      {
         switch(param1)
         {
            case PetBadgeConst.BUFF_TYPE_JOB:
               return this.jobId;
            case PetBadgeConst.BUFF_TYPE_EXCLUSIVE:
               return this.exclusiveId;
            default:
               throw new Error("PetBadgeSlot.getId error! buffType: " + param1);
         }
      }
   }
}

