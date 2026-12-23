// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 2014 ConfigReader has no getSceneResClass (mmo.revival.ConfigCompat).
package mmo.map.gamma.view
{
   import com.adobe.utils.StringUtil;
   import mmo.revival.ConfigCompat;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.aoqi.core.AQPanelSafe;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.helper.ActUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.protobuf.client.ProtoToolClient;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcGenerateInfo;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.layer.LayerManager;
   import mmo.loader.scheduler.ResPriority;
   import mmo.map.gamma.config.GammaConfig;
   import mmo.map.gamma.config.GammaEtConfigReader;
   import mmo.map.gamma.define.GammaEtInfo;
   import mmo.map.gamma.define.GammaRecordEtInfo;
   import mmo.map.gamma.define.GammaRecordInfo;
   import mmo.play.scene.SceneManager;
   
   public class GammaMainPanel extends AQPanelSafe
   {
      
      private var _npcSvc:INpcService = ServiceContainer.getService(INpcService);
      
      private var _sceneSearcher:GammaSearchScene;
      
      private var _recordHandler:GammaRecord;
      
      private var _loader:CustomLoader;
      
      private var _bgCon:Sprite;
      
      private var _etCon:Sprite;
      
      private var _npcCon:Sprite;
      
      private var _spMenu:Sprite;
      
      private var _spInputTips:Sprite;
      
      private var _spInputUserTips:Sprite;
      
      private var _curMailerUserNames:String;
      
      private var _modifyMailerCallBack:Function;
      
      private var _curEtInfo:GammaEtInfo;
      
      private var _isChangeSceneDoing:Boolean;
      
      private var _menuOriPoint:Point;
      
      private var _mouseOriPoint:Point;
      
      private var _etOriPoint:Point;
      
      private var _recordId:int;
      
      private var _bgMoveIndex:int;
      
      private var _curSceneName:String;
      
      private var _curSceneDesc:String;
      
      private var _arrayShowNpcInfos:Array;
      
      private const MailerLocalKey:String = "gamma_mailer";
      
      public function GammaMainPanel()
      {
         super(GammaConfig.url("map_gamma"),GammaConfig.cls("MainView"));
      }
      
      override protected function dispose() : void
      {
         this._sceneSearcher.dispose();
         this._sceneSearcher = null;
         this._recordHandler.dispose();
         this._recordHandler = null;
         this._loader.removeEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadScene);
         this._loader.removeEventListener(CustomLoaderEvent.onError,this.onLoadError);
         this._loader = null;
         super.dispose();
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.initSubPanel();
         this.refreshSubPanel();
         this.trySetScene();
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["btnShowScene"] = function():*
         {
            _sceneSearcher.showView();
         };
         map["btnShowRecord"] = function():*
         {
            _recordHandler.showView();
         };
         map["btnHideMenu"] = function():*
         {
            onClickHideMenu();
         };
         map["btnDelEt"] = function():*
         {
            onClickDelEt();
         };
         map["btnTips"] = function():*
         {
            onClickSetTips();
         };
         map["btnHideTips"] = function():*
         {
            hideInputTips();
         };
         map["btnConfirmTips"] = function():*
         {
            onConfirmInputTips();
         };
         map["btnModifyMailer"] = function():*
         {
            onClickModifyMailerTips();
         };
         map["btnHideUserTips"] = function():*
         {
            hideInputUserTips();
         };
         map["btnConfirmUserTips"] = function():*
         {
            onConfirmInputUserTips();
         };
         map["btnChangeScene"] = function():*
         {
            onClickChangeScene();
         };
         map["btnSubmit"] = function():*
         {
            onClickSubmit();
         };
         map["btnCleanTask"] = function():*
         {
            onClickCleanTask();
         };
         map["btnResetBg"] = function():*
         {
            onClickResetBg();
         };
         map["btnL"] = function():*
         {
            onClickLeftMoveBg();
         };
         map["btnR"] = function():*
         {
            onClickRightMoveBg();
         };
         map["btnExcelTask"] = function():*
         {
            onClickExcelTask();
         };
         map["btnArtTask"] = function():*
         {
            onClickArtTask();
         };
      }
      
      private function initSubPanel() : void
      {
         this._recordId = 0;
         this._bgMoveIndex = 0;
         this._isChangeSceneDoing = false;
         this._loader = new CustomLoader(ResPriority.HIGHEST,true,this.domain);
         this._loader.addEventListener(CustomLoaderEvent.onLoadCompleted,this.onLoadScene);
         this._loader.addEventListener(CustomLoaderEvent.onError,this.onLoadError);
         this._bgCon = this.getChild("bgCon");
         this._etCon = this.getChild("etCon");
         this._npcCon = this.getChild("npcCon");
         this._spMenu = this.getChild("spMenu");
         this._spInputTips = this.getChild("spInputTips");
         this._spInputUserTips = this.getChild("spInputUserTips");
         var _loc1_:Object = LocalStore.getValue(this.MailerLocalKey,UserInfo.userName);
         if(_loc1_ != null)
         {
            this._curMailerUserNames = _loc1_.toString();
         }
         else
         {
            this._curMailerUserNames = "";
         }
         this.hideMenu();
         this.hideInputTips();
         this.hideInputUserTips();
         this._sceneSearcher = new GammaSearchScene(this.trySetScene,this.getChild("sceneSearch"));
         this._recordHandler = new GammaRecord(this.onDelRecord,this.getChild("spRecord"));
      }
      
      private function refreshSubPanel() : void
      {
         if(StringUtil.isNullOrEmpty(this._curMailerUserNames))
         {
            this.setText("txtMailer","无");
         }
         else
         {
            this.setText("txtMailer",this._curMailerUserNames);
         }
      }
      
      private function trySetScene(param1:Object = null) : void
      {
         if(param1 != null && this._curSceneName == param1["name"])
         {
            return;
         }
         if(this._curEtInfo != null)
         {
            if(this._isChangeSceneDoing)
            {
               this.handlePreChangeNewScene(param1["name"],param1["desc"]);
            }
            else
            {
               this.onClickHideMenu();
            }
         }
         if(param1 == null)
         {
            this._curSceneName = SceneManager.getInstance().loadedSceneInfo.sceneName;
            this._curSceneDesc = SceneManager.getInstance().loadedSceneInfo.sceneDesc;
         }
         else
         {
            this._curSceneName = param1["name"];
            this._curSceneDesc = param1["desc"];
         }
         this.setText("txtSceneName",this._curSceneDesc);
         this.initSceneBg(this._curSceneName);
         this.initSceneNpc(this._curSceneName);
         this.initSceneEt(this._curSceneName);
         this.resetBgMoveState();
      }
      
      private function onDelRecord(param1:GammaRecordInfo) : void
      {
      }
      
      private function onLoadError(param1:CustomLoaderEvent) : void
      {
         NewDialog.showFailMessage("加载失败，请重试……");
      }
      
      private function onLoadScene(param1:CustomLoaderEvent) : void
      {
      }
      
      private function initSceneBg(param1:String) : void
      {
         var _loc2_:String = ConfigReader.instance.getSceneSwf(param1);
         if(_loc2_ == null || _loc2_ == "")
         {
            NewDialog.showMessage("没有找到场景对应swf信息！" + param1);
            return;
         }
         var _loc3_:String = ConfigCompat.getSceneResClass(param1);
         LoadResUtil.loadRes(_loc2_,_loc3_,this.onLoadSceneRes,this.domain);
      }
      
      private function onLoadSceneRes(param1:Sprite) : void
      {
         var _loc2_:Sprite = param1.getChildByName("background") as Sprite;
         DisplayUtil.clearContainer(this._bgCon);
         this._bgCon.addChild(_loc2_);
      }
      
      private function initSceneNpc(param1:String) : void
      {
         var _loc2_:int = 0;
         var _loc3_:NpcGenerateInfo = null;
         DisplayUtil.clearContainer(this._npcCon);
         this._arrayShowNpcInfos = [];
         var _loc4_:Array = this._npcSvc.getAllNpcGenerateInfoByScene(param1);
         _loc2_ = 0;
         while(_loc2_ < _loc4_.length)
         {
            _loc3_ = _loc4_[_loc2_];
            this.checkNeedShow(_loc3_,this._arrayShowNpcInfos);
            _loc2_++;
         }
         if(this._arrayShowNpcInfos.length <= 0)
         {
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < this._arrayShowNpcInfos.length)
         {
            _loc3_ = this._arrayShowNpcInfos[_loc2_];
            this._npcSvc.loadNpcSceneView(_loc3_.id,_loc3_.viewId,this.domain,this.onLoadedNpcView,null);
            _loc2_++;
         }
      }
      
      private function onLoadedNpcView(param1:int, param2:Sprite) : void
      {
         if(this._npcCon == null)
         {
            return;
         }
         var _loc3_:NpcGenerateInfo = this.getNpcInfoById(param1);
         if(_loc3_ == null)
         {
            return;
         }
         this._npcCon.addChild(param2);
         param2.x = _loc3_.x;
         param2.y = _loc3_.y;
      }
      
      private function getNpcInfoById(param1:int) : NpcGenerateInfo
      {
         var _loc2_:NpcGenerateInfo = null;
         var _loc3_:int = 0;
         while(_loc3_ < this._arrayShowNpcInfos.length)
         {
            _loc2_ = this._arrayShowNpcInfos[_loc3_];
            if(_loc2_.id == param1)
            {
               return _loc2_;
            }
            _loc3_++;
         }
         return null;
      }
      
      private function checkNeedShow(param1:NpcGenerateInfo, param2:Array) : void
      {
         var _loc3_:NpcGenerateInfo = null;
         var _loc4_:* = int(param2.length - 1);
         while(_loc4_ >= 0)
         {
            _loc3_ = param2[_loc4_];
            if(param1.x == _loc3_.x && param1.y == _loc3_.y)
            {
               return;
            }
            _loc4_--;
         }
         param2.push(param1);
      }
      
      private function initSceneEt(param1:String) : void
      {
         var _loc2_:int = 0;
         var _loc3_:GammaEtInfo = null;
         var _loc5_:Object = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         DisplayUtil.clearContainer(this._etCon);
         var _loc4_:Array = GammaEtConfigReader.instance.getSceneObjectListBySceneName(param1);
         var _loc6_:Array = this._recordHandler.getAllNewChangeSceneEtData(param1);
         _loc2_ = 0;
         while(_loc2_ < _loc6_.length)
         {
            _loc5_ = _loc6_[_loc2_];
            _loc3_ = GammaEtConfigReader.instance.getSceneObjectInfoByEtName(_loc5_["scene"],_loc5_["etName"]);
            if(_loc3_ != null)
            {
               _loc4_.push(_loc3_);
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < _loc4_.length)
         {
            _loc3_ = _loc4_[_loc2_];
            if(!this._recordHandler.isSceneEtDelOrRemoved(this._curSceneName,_loc3_.name))
            {
               _loc3_.clearNewInfo();
               _loc7_ = this._recordHandler.getEtNewTips(this._curSceneName,_loc3_.name);
               if(_loc7_ != "")
               {
                  _loc3_.newTips = _loc7_;
               }
               _loc8_ = this._recordHandler.getSceneEtNewpoint(this._curSceneName,_loc3_.name);
               if(_loc8_ != "")
               {
                  _loc3_.newPointStr = _loc8_;
               }
               _loc3_.loadAndAddSceneObject(this.onClickEt,this._etCon,this.domain);
            }
            _loc2_++;
         }
      }
      
      private function hideInputTips() : void
      {
         this._spInputTips.visible = false;
      }
      
      private function showInputTips(param1:String) : void
      {
         this._spInputTips.visible = true;
         this.setText([this._spInputTips,"txtInput"],param1);
      }
      
      private function onConfirmInputTips() : void
      {
         this.hideInputTips();
         var _loc1_:String = TextField(this.getChild([this._spInputTips,"txtInput"])).text;
         _loc1_ = StringUtil.trim(_loc1_);
         if(_loc1_ == this._curEtInfo.getShowTips())
         {
            return;
         }
         this._curEtInfo.setNewTips(_loc1_);
         var _loc2_:GammaRecordInfo = this.getOneNewRecord();
         _loc2_.setModifyTips(_loc1_);
         this._recordHandler.addOneRecord(_loc2_);
      }
      
      private function onClickModifyMailerTips() : void
      {
         this._modifyMailerCallBack = null;
         this.showInputUserTips(this._curMailerUserNames);
      }
      
      private function checkShowModifyMailerTips(param1:Function) : Boolean
      {
         if(!StringUtil.isNullOrEmpty(this._curMailerUserNames))
         {
            return true;
         }
         this._modifyMailerCallBack = param1;
         this.showInputUserTips(this._curMailerUserNames);
         return false;
      }
      
      private function hideInputUserTips() : void
      {
         this._spInputUserTips.visible = false;
      }
      
      private function showInputUserTips(param1:String) : void
      {
         this._spInputUserTips.visible = true;
         this.setText([this._spInputUserTips,"txtInput"],param1);
      }
      
      private function onConfirmInputUserTips() : void
      {
         this.hideInputUserTips();
         var _loc1_:String = TextField(this.getChild([this._spInputUserTips,"txtInput"])).text;
         this._curMailerUserNames = StringUtil.trim(_loc1_);
         LocalStore.setValue(this.MailerLocalKey,this._curMailerUserNames,UserInfo.userName);
         this.refreshSubPanel();
         ActUtil.applyCallback(this._modifyMailerCallBack);
      }
      
      private function onClickHideMenu() : void
      {
         this._isChangeSceneDoing = false;
         this.hideMenu();
         this.cleanCurEtInfo();
      }
      
      private function handlePreChangeNewScene(param1:String, param2:String) : void
      {
         var _loc3_:GammaRecordInfo = this.getOneNewRecord();
         _loc3_.setChangeScene(param1,param2);
         this._recordHandler.addOneRecord(_loc3_);
         this.onClickHideMenu();
      }
      
      private function onClickDelEt() : void
      {
         if(this.checkIsDoingMoveScne())
         {
            return;
         }
         NewDialogWithCallback.showComfirmDialog("确定要删除这个物件吗？",this.onConfirmDel);
      }
      
      private function onConfirmDel() : void
      {
         var _loc1_:GammaRecordInfo = this.getOneNewRecord();
         _loc1_.setRemoveEt();
         this._recordHandler.addOneRecord(_loc1_);
         var _loc2_:InteractiveObject = this._curEtInfo.view;
         this.onClickHideMenu();
         DisplayUtil.stopAndRemove(_loc2_);
      }
      
      private function onClickSetTips() : void
      {
         if(this.checkIsDoingMoveScne())
         {
            return;
         }
         this.showInputTips(this._curEtInfo.getShowTips());
      }
      
      private function onClickChangeScene() : void
      {
         NewDialogWithCallback.showComfirmDialog("确定要把这个物件挪到其他场景吗？",this.onConfirmChangeScene);
      }
      
      private function onConfirmChangeScene() : void
      {
         this._isChangeSceneDoing = true;
         this._sceneSearcher.showView();
      }
      
      private function cleanCurEtInfo() : void
      {
         if(this._curEtInfo != null)
         {
            this._curEtInfo.view.removeEventListener(MouseEvent.MOUSE_DOWN,this.onMouseEtDown);
            this._curEtInfo.view.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseEtUp);
            this._curEtInfo.view.removeEventListener(MouseEvent.MOUSE_MOVE,this.onStartMove);
         }
         this._curEtInfo = null;
      }
      
      private function hideMenu() : void
      {
         this._spMenu.visible = false;
      }
      
      private function showMenu(param1:Number, param2:Number) : void
      {
         this._spMenu.visible = true;
         this._spMenu.x = param1;
         this._spMenu.y = param2;
      }
      
      private function checkIsDoingMoveScne() : Boolean
      {
         if(this._isChangeSceneDoing)
         {
            NewDialog.showMessage("锁定移动物件到其他场景，可点击【完成】");
            return true;
         }
         return false;
      }
      
      private function onClickEt(param1:GammaEtInfo) : void
      {
         if(this._curEtInfo != null)
         {
            if(this._curEtInfo.name == param1.name)
            {
               return;
            }
            this.onClickHideMenu();
         }
         this._curEtInfo = param1;
         this.showMenu(LayerManager.stage.mouseX,LayerManager.stage.mouseY);
         this._curEtInfo.view.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseEtDown);
      }
      
      private function onMouseEtDown(param1:MouseEvent) : void
      {
         this._mouseOriPoint = new Point(LayerManager.stage.mouseX,LayerManager.stage.mouseY);
         this._menuOriPoint = new Point(this._spMenu.x,this._spMenu.y);
         this._etOriPoint = new Point(this._curEtInfo.view.x,this._curEtInfo.view.y);
         this._curEtInfo.view.addEventListener(MouseEvent.MOUSE_UP,this.onMouseEtUp);
         this._curEtInfo.view.addEventListener(MouseEvent.MOUSE_MOVE,this.onStartMove);
      }
      
      private function onMouseEtUp(param1:MouseEvent) : void
      {
         this._curEtInfo.view.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseEtUp);
         this._curEtInfo.view.removeEventListener(MouseEvent.MOUSE_MOVE,this.onStartMove);
         var _loc2_:Number = LayerManager.stage.mouseX - this._mouseOriPoint.x;
         var _loc3_:Number = LayerManager.stage.mouseY - this._mouseOriPoint.y;
         if(Math.abs(_loc2_) <= 5 && Math.abs(_loc3_) <= 5)
         {
            return;
         }
         var _loc4_:GammaRecordInfo = this.getOneNewRecord();
         _loc4_.setMovePoint(this.getPointString(this._curEtInfo.view.x,this._curEtInfo.view.y));
         this._recordHandler.addOneRecord(_loc4_);
      }
      
      private function onStartMove(param1:MouseEvent) : void
      {
         var _loc2_:Number = LayerManager.stage.mouseX - this._mouseOriPoint.x;
         var _loc3_:Number = LayerManager.stage.mouseY - this._mouseOriPoint.y;
         if(Math.abs(_loc2_) <= 5 && Math.abs(_loc3_) <= 5)
         {
            return;
         }
         this._spMenu.x = this._menuOriPoint.x + _loc2_;
         this._spMenu.y = this._menuOriPoint.y + _loc3_;
         this._curEtInfo.view.x = this._etOriPoint.x + _loc2_;
         this._curEtInfo.view.y = this._etOriPoint.y + _loc3_;
      }
      
      private function getPointString(param1:Number, param2:Number) : String
      {
         return param1 + "," + param2;
      }
      
      private function getOneNewRecord() : GammaRecordInfo
      {
         ++this._recordId;
         var _loc1_:GammaRecordEtInfo = new GammaRecordEtInfo();
         _loc1_.sceneName = this._curSceneName;
         _loc1_.sceneDesc = this._curSceneDesc;
         _loc1_.etName = this._curEtInfo.name;
         _loc1_.etTips = this._curEtInfo.tips;
         _loc1_.etPoint = this._curEtInfo.pointString;
         return new GammaRecordInfo(this._recordId,_loc1_);
      }
      
      private function onClickSubmit() : void
      {
         var strMsg:String = this._recordHandler.getAllRecordString();
         if(strMsg == "")
         {
            NewDialog.showMessage("没有修改记录，不需要上传");
            return;
         }
         if(!this.checkShowModifyMailerTips(this.onClickSubmit))
         {
            return;
         }
         ProtoToolClient.instance.upload(ProtoToolClient.Type_SceneEt,strMsg,function(param1:String):*
         {
            NewDialog.showMessage(param1 + "\n等邮件结果生效，请勿重复操作~");
         },this._curMailerUserNames);
      }
      
      private function refreshBgPos() : void
      {
         this._bgCon.x = this._bgMoveIndex * 50;
         this._etCon.x = this._bgMoveIndex * 50;
         this._npcCon.x = this._bgMoveIndex * 50;
      }
      
      private function resetBgMoveState() : void
      {
         this._bgMoveIndex = 0;
         this.refreshBgPos();
      }
      
      private function onClickResetBg() : void
      {
         this.resetBgMoveState();
      }
      
      private function onClickLeftMoveBg() : void
      {
         ++this._bgMoveIndex;
         this.refreshBgPos();
      }
      
      private function onClickRightMoveBg() : void
      {
         --this._bgMoveIndex;
         this.refreshBgPos();
      }
      
      private function onClickCleanTask() : void
      {
         if(!this.checkShowModifyMailerTips(this.onClickCleanTask))
         {
            return;
         }
         NewDialogWithCallback.showComfirmDialog("【应急操作】确定执行删除无效场景物件配置（包含空链接的和错误场景名称的）吗？\n (1、需先补齐本周物件excel活动链接！\n 2、如疑惑，建议询问开发人员）",this.onConfirmCleanTask);
      }
      
      private function onConfirmCleanTask() : void
      {
         ProtoToolClient.instance.upload(ProtoToolClient.Type_SceneEt_Clean,"",function(param1:String):*
         {
            NewDialog.showMessage("已经通知服务器处理，等待邮件或者企业微信通知！请勿重复操作~");
         },this._curMailerUserNames);
      }
      
      private function onClickExcelTask() : void
      {
         if(!this.checkShowModifyMailerTips(this.onClickExcelTask))
         {
            return;
         }
         NewDialogWithCallback.showComfirmDialog("【应急操作】确定重新触发集成【场景物件--配置】吗？",this.onConfirmExcelTask);
      }
      
      private function onConfirmExcelTask() : void
      {
         ProtoToolClient.instance.upload(ProtoToolClient.Type_Excel_Task,"",function(param1:String):*
         {
            NewDialog.showMessage("已经通知服务器处理，等待邮件或者企业微信通知！请勿重复操作~");
         },this._curMailerUserNames);
      }
      
      private function onClickArtTask() : void
      {
         if(!this.checkShowModifyMailerTips(this.onClickArtTask))
         {
            return;
         }
         NewDialogWithCallback.showComfirmDialog("【应急操作】确定重新触发集成本周【场景物件--资源】吗？",this.onConfirmArtTask);
      }
      
      private function onConfirmArtTask() : void
      {
         ProtoToolClient.instance.upload(ProtoToolClient.Type_Art_Task,"",function(param1:String):*
         {
            NewDialog.showMessage("已经通知服务器处理，等待邮件或者企业微信通知！请勿重复操作~");
         },this._curMailerUserNames);
      }
   }
}

