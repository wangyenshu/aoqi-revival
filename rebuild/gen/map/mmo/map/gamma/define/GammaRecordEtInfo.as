// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.gamma.define
{
   public class GammaRecordEtInfo
   {
      
      public var sceneName:String;
      
      public var sceneDesc:String;
      
      public var etName:String;
      
      public var etTips:String;
      
      public var etPoint:String;
      
      public function GammaRecordEtInfo()
      {
         super();
      }
      
      private function toObj() : Object
      {
         var _loc1_:Object = {};
         _loc1_["name"] = this.sceneName;
         _loc1_["desc"] = this.sceneDesc;
         _loc1_["etName"] = this.etName;
         _loc1_["tips"] = this.etTips;
         _loc1_["point"] = this.etPoint;
         return _loc1_;
      }
      
      public function getObjString() : String
      {
         var _loc2_:String = null;
         var _loc4_:String = null;
         var _loc1_:String = "";
         var _loc3_:Object = this.toObj();
         for(_loc4_ in _loc3_)
         {
            _loc2_ = "\"" + _loc4_ + "\":" + "\"" + _loc3_[_loc4_] + "\"";
            if(_loc1_ != "")
            {
               _loc1_ += ",";
            }
            _loc1_ += _loc2_;
         }
         _loc1_ = "{" + _loc1_;
         return _loc1_ + "}";
      }
   }
}

