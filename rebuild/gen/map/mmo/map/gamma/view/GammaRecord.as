// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.gamma.view
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.dialog.common.strategy.PageComponentStrategy;
   import mmo.common.helper.ActUtil;
   import mmo.map.gamma.define.GammaRecordInfo;
   
   public class GammaRecord
   {
      
      private var _res:Sprite;
      
      private var _callBack:Function;
      
      private var _resHelper:SetResPacker;
      
      private var _arrayDatas:Array;
      
      private var _arrayShowData:Array;
      
      private var _page:PageComponentStrategy;
      
      private const TotalItem:int = 4;
      
      public function GammaRecord(param1:Function, param2:Sprite)
      {
         super();
         this._res = param2;
         this._callBack = param1;
         this.initRes();
         this.hideView();
      }
      
      public function dispose() : void
      {
         this._res.removeEventListener(MouseEvent.CLICK,this.onClickView);
         this._resHelper = null;
         this._page.dispose();
         this._page = null;
      }
      
      public function addOneRecord(param1:GammaRecordInfo) : void
      {
         this.checkRemoveSameRecord(param1.type,param1.oldEtInfo.sceneName,param1.oldEtInfo.etName);
         this._arrayDatas.push(param1);
         this.resetPage(1);
      }
      
      public function getAllRecordString() : String
      {
         var _loc2_:GammaRecordInfo = null;
         if(this._arrayDatas.length <= 0)
         {
            return "";
         }
         var _loc1_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < this._arrayDatas.length)
         {
            _loc2_ = this._arrayDatas[_loc3_];
            if(_loc1_ != "")
            {
               _loc1_ += ",";
            }
            _loc1_ += _loc2_.getObjString();
            _loc3_++;
         }
         _loc1_ = "{\"data\":[" + _loc1_;
         return _loc1_ + "]}";
      }
      
      private function getAllRecord() : Array
      {
         return this._arrayDatas;
      }
      
      public function getAllNewChangeSceneEtData(param1:String) : Array
      {
         var _loc3_:GammaRecordInfo = null;
         var _loc4_:Object = null;
         var _loc2_:Array = [];
         var _loc5_:int = 0;
         while(_loc5_ < this._arrayDatas.length)
         {
            _loc3_ = this._arrayDatas[_loc5_];
            if(_loc3_.isChangeSceneType())
            {
               if(_loc3_.newSceneName == param1)
               {
                  _loc4_ = {};
                  _loc4_["scene"] = _loc3_.oldEtInfo.sceneName;
                  _loc4_["etName"] = _loc3_.oldEtInfo.etName;
                  _loc2_.push(_loc4_);
               }
            }
            _loc5_++;
         }
         return _loc2_;
      }
      
      public function isSceneEtDelOrRemoved(param1:String, param2:String) : Boolean
      {
         var _loc3_:GammaRecordInfo = null;
         var _loc4_:int = 0;
         while(_loc4_ < this._arrayDatas.length)
         {
            _loc3_ = this._arrayDatas[_loc4_];
            if(_loc3_.isRemoveEtType() || _loc3_.isChangeSceneType())
            {
               if(_loc3_.checkIsSelfOldEt(param1,param2))
               {
                  return true;
               }
            }
            _loc4_++;
         }
         return false;
      }
      
      public function getSceneEtNewpoint(param1:String, param2:String) : String
      {
         var _loc4_:GammaRecordInfo = null;
         var _loc3_:String = "";
         var _loc5_:int = 0;
         while(_loc5_ < this._arrayDatas.length)
         {
            _loc4_ = this._arrayDatas[_loc5_];
            if(_loc4_.isMovePointType())
            {
               if(_loc4_.checkIsSelfEt(param1,param2))
               {
                  _loc3_ = _loc4_.newPoint;
               }
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      public function getEtNewTips(param1:String, param2:String) : String
      {
         var _loc4_:GammaRecordInfo = null;
         var _loc3_:String = "";
         var _loc5_:int = 0;
         while(_loc5_ < this._arrayDatas.length)
         {
            _loc4_ = this._arrayDatas[_loc5_];
            if(_loc4_.isModifyTipsType())
            {
               if(_loc4_.checkIsSelfEt(param1,param2))
               {
                  _loc3_ = _loc4_.newTips;
               }
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      public function showView() : void
      {
         this._res.visible = !this._res.visible;
      }
      
      private function hideView() : void
      {
         this._res.visible = false;
      }
      
      private function initRes() : void
      {
         this._resHelper = new SetResPacker(this._res);
         this._res.addEventListener(MouseEvent.CLICK,this.onClickView);
         this._arrayDatas = [];
         this._arrayShowData = [];
         this._page = new PageComponentStrategy(this._arrayDatas,this.changedUpdateFun,this.TotalItem);
         this._page.init(this._res);
      }
      
      private function changedUpdateFun(param1:Array) : void
      {
         var _loc3_:String = null;
         this._arrayShowData = param1;
         var _loc2_:int = int(this._arrayShowData.length);
         var _loc4_:int = 0;
         while(_loc4_ < this.TotalItem)
         {
            _loc3_ = "item_" + _loc4_;
            if(_loc4_ >= _loc2_)
            {
               this._resHelper.setVisible(_loc3_,false);
            }
            else
            {
               this._resHelper.setVisible(_loc3_,true);
               this._resHelper.setText([_loc3_,"txtName"],this.getRecordMsg(this._arrayShowData[_loc4_]));
            }
            _loc4_++;
         }
      }
      
      private function resetPage(param1:int = -1) : void
      {
         var _loc2_:Array = this._arrayDatas.concat();
         _loc2_.reverse();
         if(param1 < 0)
         {
            param1 = int(this._page.currentPage);
         }
         this._page.updateData(_loc2_,param1,true);
      }
      
      private function checkRemoveSameRecord(param1:int, param2:String, param3:String) : void
      {
         var _loc4_:GammaRecordInfo = null;
         var _loc5_:* = int(this._arrayDatas.length - 1);
         while(_loc5_ >= 0)
         {
            _loc4_ = this._arrayDatas[_loc5_];
            if(_loc4_.type == param1 && _loc4_.oldEtInfo.sceneName == param2 && _loc4_.oldEtInfo.etName == param3)
            {
               this._arrayDatas.splice(_loc5_,1);
            }
            _loc5_--;
         }
      }
      
      private function onClickView(param1:MouseEvent) : void
      {
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc2_:String = DisplayObject(param1.target).name;
         if(_loc2_ == "btnHideRecord")
         {
            this.hideView();
            return;
         }
         if(_loc2_ == "btnDelMsg")
         {
            _loc3_ = DisplayObject(param1.target).parent.name;
            _loc4_ = int(_loc3_.split("_")[1]);
            this.tryDelRecord(_loc4_);
            return;
         }
      }
      
      private function tryDelRecord(param1:int) : void
      {
         var record:GammaRecordInfo = null;
         var index:int = param1;
         record = this._arrayShowData[index];
         NewDialogWithCallback.showComfirmDialog("这个只是删除操作记录，最新物件效果，需要切换场景更新！确定要删除这个操作记录吗？",function():*
         {
            confirmDedRecord(record);
         });
      }
      
      private function confirmDedRecord(param1:GammaRecordInfo) : void
      {
         var _loc2_:int = param1.id;
         this.tryDelRecordById(_loc2_);
         this.resetPage();
         ActUtil.applyCallback(this._callBack,[param1]);
      }
      
      private function tryDelRecordById(param1:int) : void
      {
         var _loc2_:GammaRecordInfo = null;
         var _loc3_:* = int(this._arrayDatas.length - 1);
         while(_loc3_ >= 0)
         {
            _loc2_ = this._arrayDatas[_loc3_];
            if(_loc2_.id == param1)
            {
               this._arrayDatas.splice(_loc3_,1);
            }
            _loc3_--;
         }
      }
      
      private function getRecordMsg(param1:GammaRecordInfo) : String
      {
         return param1.getRecordMsg();
      }
   }
}

