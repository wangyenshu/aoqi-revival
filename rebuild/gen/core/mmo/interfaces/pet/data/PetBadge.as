// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.petbadge.PetBadgeConst;
   
   public class PetBadge
   {
      
      private var _badgeSlot:Vector.<PetBadgeSlot>;
      
      public function PetBadge()
      {
         super();
      }
      
      public static function parseDefineStr(param1:String) : PetBadge
      {
         var defineArr:Array;
         var badge:PetBadge = null;
         var defineStr:String = param1;
         if(StringUtil.isNullOrEmpty(defineStr))
         {
            throw new Error("Invalid PetBadge defineStr: " + defineStr);
         }
         badge = new PetBadge();
         defineArr = defineStr.split("|");
         badge._badgeSlot = new Vector.<PetBadgeSlot>(defineArr.length);
         defineArr.forEach(function(param1:String, param2:int, param3:Array):void
         {
            badge._badgeSlot[param2] = PetBadgeSlot.parseServerInfo(param1);
         });
         return badge;
      }
      
      public function get slotLength() : int
      {
         return this._badgeSlot.length;
      }
      
      public function get slots() : Vector.<PetBadgeSlot>
      {
         return this._badgeSlot;
      }
      
      public function getSlot(param1:int) : PetBadgeSlot
      {
         return this._badgeSlot[param1];
      }
      
      public function getId(param1:int, param2:int) : int
      {
         var _loc3_:PetBadgeSlot = this._badgeSlot[param1];
         switch(param2)
         {
            case PetBadgeConst.BUFF_TYPE_JOB:
               return _loc3_.jobId;
            case PetBadgeConst.BUFF_TYPE_EXCLUSIVE:
               return _loc3_.exclusiveId;
            default:
               return PetBadgeConst.ID_NULL;
         }
      }
   }
}

