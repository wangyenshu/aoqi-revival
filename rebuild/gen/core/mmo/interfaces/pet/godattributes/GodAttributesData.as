// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.godattributes
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.material.MaterialCommonData;
   
   public class GodAttributesData
   {
      
      public var sourceRaceId:int;
      
      public var targetRaceId:int;
      
      public var sourceName:String;
      
      public var targetName:String;
      
      public var attributesName:String;
      
      public var limitLevel:int;
      
      public var materialCosts:Array;
      
      public var oneKey:int;
      
      public var oneKeyPut0:int;
      
      public var oneKeyPut1:int;
      
      public var isOnline:Boolean;
      
      public var noLimitMaterial:MaterialCommonData;
      
      public var groupId:int;
      
      public var extRaceIds:Array = [];
      
      public function GodAttributesData()
      {
         super();
      }
      
      public static function parseXmlInfo(param1:Object) : GodAttributesData
      {
         var _loc2_:GodAttributesData = new GodAttributesData();
         _loc2_.sourceRaceId = int(param1.@originalRaceId);
         _loc2_.targetRaceId = int(param1.@wakeRaceId);
         _loc2_.sourceName = String(param1.@originalPetName);
         _loc2_.targetName = String(param1.@wakePetName);
         _loc2_.attributesName = String(param1.@godRaceTypeDesc);
         _loc2_.limitLevel = int(param1.@minLevel);
         _loc2_.materialCosts = MaterialCommonData.parseStrToArray(String(param1.@needPetRaceId),true);
         _loc2_.oneKey = int(param1.@oneClickWakePrice);
         _loc2_.oneKeyPut0 = int(param1.@diamondPutKingPrice);
         _loc2_.oneKeyPut1 = int(param1.@diamondPutPetMaterial);
         _loc2_.isOnline = int(param1.@isOnLine) == 1 ? true : false;
         var _loc3_:int = int(param1.@masterPetRaceId);
         if(_loc3_ > 0)
         {
            _loc2_.noLimitMaterial = MaterialCommonData.create("100:" + _loc3_ + ":1");
         }
         _loc2_.groupId = StringUtil.isNullOrEmpty(param1.@groupId) ? 0 : int(param1.@groupId);
         _loc2_.extRaceIds = StringUtil.isNullOrEmpty(param1.@extRaceIds) ? [] : String(param1.@extRaceIds).split(",");
         return _loc2_;
      }
      
      public static function parse(param1:Object) : GodAttributesData
      {
         var _loc2_:GodAttributesData = new GodAttributesData();
         _loc2_.sourceRaceId = param1.sourceRaceId;
         _loc2_.targetRaceId = param1.targetRaceId;
         _loc2_.sourceName = param1.sourceName;
         _loc2_.targetName = param1.targetName;
         _loc2_.attributesName = param1.attributesName;
         _loc2_.limitLevel = param1.limitLevel;
         _loc2_.materialCosts = MaterialCommonData.parseStrToArray(param1.materialCostStr);
         _loc2_.oneKey = param1.oneKey;
         _loc2_.oneKeyPut0 = param1.oneKeyPut0;
         _loc2_.oneKeyPut1 = param1.oneKeyPut1;
         _loc2_.isOnline = parseInt(param1.isOnline) == 1 ? true : false;
         if(param1.noLimitMaterial != null && param1.noLimitMaterial != "")
         {
            _loc2_.noLimitMaterial = MaterialCommonData.create("100:" + param1.noLimitMaterial + ":1");
         }
         return _loc2_;
      }
      
      public function hasAppointedMaterials() : Boolean
      {
         if(this.materialCosts == null)
         {
            return false;
         }
         return this.materialCosts.length > 0 ? true : false;
      }
      
      public function getMaterialCommonData(param1:*) : MaterialCommonData
      {
         if(this.materialCosts == null)
         {
            return null;
         }
         return this.materialCosts[param1];
      }
   }
}

