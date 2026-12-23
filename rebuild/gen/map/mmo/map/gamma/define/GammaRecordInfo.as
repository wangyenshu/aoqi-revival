// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.gamma.define
{
   public class GammaRecordInfo
   {
      
      public static const Type_Move:int = 1;
      
      public static const Type_Remove:int = 2;
      
      public static const Type_ChangeScene:int = 3;
      
      public static const Type_ModifyTips:int = 4;
      
      private var _type:int;
      
      private var _id:int;
      
      private var _oldEtInfo:GammaRecordEtInfo;
      
      private var _newSceneName:String = "";
      
      private var _newSceneDesc:String = "";
      
      private var _newPoint:String = "";
      
      private var _newTips:String = "";
      
      public function GammaRecordInfo(param1:int, param2:GammaRecordEtInfo)
      {
         super();
         this._id = param1;
         this._oldEtInfo = param2;
      }
      
      private function toObj() : Object
      {
         var _loc1_:Object = {};
         _loc1_["type"] = this._type;
         _loc1_["old"] = this._oldEtInfo.getObjString();
         if(this.isMovePointType())
         {
            _loc1_["point"] = this._newPoint;
         }
         else if(this.isChangeSceneType())
         {
            _loc1_["scene"] = this._newSceneName;
            _loc1_["desc"] = this._newSceneDesc;
         }
         else if(this.isModifyTipsType())
         {
            _loc1_["tips"] = this._newTips;
         }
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
            if(_loc4_ == "old")
            {
               _loc2_ = "\"" + _loc4_ + "\":" + _loc3_[_loc4_];
            }
            else
            {
               _loc2_ = "\"" + _loc4_ + "\":" + "\"" + _loc3_[_loc4_] + "\"";
            }
            if(_loc1_ != "")
            {
               _loc1_ += ",";
            }
            _loc1_ += _loc2_;
         }
         _loc1_ = "{" + _loc1_;
         return _loc1_ + "}";
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function isMovePointType() : Boolean
      {
         return this._type == Type_Move;
      }
      
      public function setMovePoint(param1:String) : void
      {
         this._type = Type_Move;
         this._newPoint = param1;
      }
      
      public function isRemoveEtType() : Boolean
      {
         return this._type == Type_Remove;
      }
      
      public function setRemoveEt() : void
      {
         this._type = Type_Remove;
      }
      
      public function isChangeSceneType() : Boolean
      {
         return this._type == Type_ChangeScene;
      }
      
      public function setChangeScene(param1:String, param2:String) : void
      {
         this._type = Type_ChangeScene;
         this._newSceneName = param1;
         this._newSceneDesc = param2;
      }
      
      public function isModifyTipsType() : Boolean
      {
         return this._type == Type_ModifyTips;
      }
      
      public function setModifyTips(param1:String) : void
      {
         this._type = Type_ModifyTips;
         this._newTips = param1;
      }
      
      public function checkIsSelfOldEt(param1:String, param2:String) : Boolean
      {
         return this.oldEtInfo.etName == param2 && this.oldEtInfo.sceneName == param1;
      }
      
      public function checkIsSelfEt(param1:String, param2:String) : Boolean
      {
         return this.oldEtInfo.etName == param2 && (this.oldEtInfo.sceneName == param1 || this.newSceneName == param1);
      }
      
      public function get oldEtInfo() : GammaRecordEtInfo
      {
         return this._oldEtInfo;
      }
      
      public function get newSceneName() : String
      {
         return this._newSceneName;
      }
      
      public function get newPoint() : String
      {
         return this._newPoint;
      }
      
      public function get newTips() : String
      {
         return this._newTips;
      }
      
      public function get newSceneDesc() : String
      {
         return this._newSceneDesc;
      }
      
      public function getRecordMsg() : String
      {
         var _loc1_:String = "【" + this.oldEtInfo.sceneDesc + "】-物件（" + this.oldEtInfo.etTips + "）\n";
         if(this.isMovePointType())
         {
            _loc1_ += "【新坐标】->" + this.newPoint;
         }
         else if(this.isRemoveEtType())
         {
            _loc1_ += "【已被删除】";
         }
         else if(this.isChangeSceneType())
         {
            _loc1_ += "【换场景】旧场景：" + this.oldEtInfo.sceneDesc + "->新场景：" + this.newSceneDesc;
         }
         else if(this.isModifyTipsType())
         {
            _loc1_ += "【提示语】：" + this.newTips;
         }
         else
         {
            _loc1_ += "未知操作类型：" + this._type;
         }
         return _loc1_;
      }
      
      public function get id() : int
      {
         return this._id;
      }
   }
}

