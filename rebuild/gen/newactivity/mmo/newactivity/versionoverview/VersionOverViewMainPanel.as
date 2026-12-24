// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the developers' export of a version's activities to a spreadsheet is left out.
package mmo.newactivity.versionoverview
{
   import flash.desktop.Clipboard;
   import flash.desktop.ClipboardFormats;
   import flash.display.DisplayObject;
   import flash.display.InteractiveObject;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.ui.Keyboard;
   import flash.utils.Dictionary;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.dialog.common.strategy.PageComponentStrategy;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.dt.GodMode;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.newactivity.NewActivityConfigInfo;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.newactivity.xml.NewActivityConfigReader;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   
   public class VersionOverViewMainPanel extends AQPanel
   {
      
      private static const MAX_HISTORY:int = 10;
      
      private static const KEY_HISTORY:String = "history";
      
      private static const MAX_SHOW_VERSION_NUM:int = 5;
      
      private static const GAP:Number = 1;
      
      private static const VERSION_GAP:Number = 20;
      
      private static const SEARCH_RESULT:String = "search_result";
      
      private static const DISPLAY_KEY:String = "versionoverviewmainpanel_display_key";
      
      private var rowNum:int;
      
      private var colNum:int;
      
      private var pageNum:int;
      
      private var _versions:Array = [];
      
      private var _pageCompoentStrategy:PageComponentStrategy;
      
      private var _spActVec:Vector.<Sprite>;
      
      private var _spVersionVec:Vector.<Sprite>;
      
      private var _spActContainer:Sprite;
      
      private var _currentVersion:String;
      
      private var _curPageActInfos:Array = [];
      
      private var _undoActInfos:Dictionary = new Dictionary(false);
      
      private const START_TIPS_TEXT:String = "输入活动名(支持拼音)或activityName搜索";
      
      private const SP_ACT_PREFIX:String = "spAct_";
      
      private var inputText:TextField;
      
      private var _isAutoCopyActLink:Boolean;
      
      private var _newactivityService:INewActivityService = forSvc(INewActivityService);
      
      private var _historyActNameQueue:Array = null;
      
      private var isHide:Boolean;
      
      private var _xDown:Boolean = false;
      
      public function VersionOverViewMainPanel()
      {
         super("newactivity/version_overview","mmo.newactivity.versionoverview.MainRes");
      }
      
      private function getParentNameStartWith(param1:*, param2:String) : DisplayObject
      {
         var _loc3_:DisplayObject = getChild(param1);
         while(_loc3_ != null && _loc3_.name.indexOf(param2) != 0)
         {
            _loc3_ = _loc3_.parent;
         }
         if(_loc3_ == null)
         {
            throw new Error(param1 + " getParant:" + param2 + " is null!");
         }
         return _loc3_;
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         var _loc1_:Sprite = getChild("spAct_0");
         var _loc2_:Sprite = getChild("spPageComp");
         this.rowNum = Math.floor((_loc2_.y - _loc1_.y - GAP) / (_loc1_.height + GAP));
         this.colNum = Math.floor((960 - _loc1_.x) / (_loc1_.width + GAP));
         this.pageNum = this.rowNum * this.colNum;
         setVisible("spAct_0",false);
         setVisible("spPageComp",false);
         setVisible("spSearch",true);
         setFrame("spSearch.mcSearch",1);
         this.inputText = getChild("spSearch.txtInput");
         this._versions = this.getVersions();
         this._currentVersion = this._versions[1];
         this._isAutoCopyActLink = this.getAutoCopy();
         setFrame("spAutoCopy.mc",this._isAutoCopyActLink ? 2 : 1);
         setMouseState("spAutoCopy",true,false);
         this.generateVersionTab();
         this.initSpActVec();
         this.initPageComponentStrategy();
      }
      
      private function getAutoCopy() : Boolean
      {
         var _loc1_:* = LocalStore.getValue("versionoverview_autocopyactlink",UserInfo.userName);
         if(_loc1_ == null)
         {
            return true;
         }
         return _loc1_;
      }
      
      private function setAutoCopy(param1:Boolean) : void
      {
         LocalStore.setValue("versionoverview_autocopyactlink",param1,UserInfo.userName);
      }
      
      override protected function beforeInitPanel() : void
      {
         this.loadAs3XlsLib(function():*
         {
            initPanel();
         });
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         this.inputText.addEventListener(Event.CHANGE,this.onInputChange);
         this.inputText.addEventListener(FocusEvent.FOCUS_OUT,this.onFocusOut);
         this.inputText.addEventListener(FocusEvent.FOCUS_IN,this.onFocusIn);
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["btnReset"] = function():void
         {
            onReset();
         };
         map["btnSearch"] = function():void
         {
            onSearch();
         };
         map["btnLockHud"] = function():void
         {
            WeChatHandler.sendMsg({
               "msgtype":"text",
               "text":{
                  "content":"锁HUD啦~~不要动CommonHudConfig.json -> " + UserInfo.userIp,
                  "mentioned_list":["@all"]
               }
            },function():void
            {
               NewDialog.showMessage("发送成功");
            },function():void
            {
               NewDialog.showMessage("发送失败");
            });
         };
         map["btnCopy"] = function():void
         {
            var copyContents:Array = null;
            copyContents = [];
            _curPageActInfos.forEach(function(param1:NewActivityConfigInfo, param2:int, param3:*):*
            {
               copyContents.push(param1.copyLink);
            });
            copyWords(copyContents.join("\n"));
            NewDialogWithCallback.showSucceedMessage("当前页活动的跳转链接已经复制至你的粘贴板了哦");
         };
         map["btnDisplay"] = function():void
         {
            if(isHide)
            {
               display();
            }
            else
            {
               hide();
            }
         };
         map["btnExcel"] = function():void
         {
            var _loc1_:Array = NewActivityConfigReader.instance.version2ActivityListMap[_currentVersion];
            // (the export to a spreadsheet is left out)
            setVisible(_spActContainer,false);
         };
         map["spAutoCopy"] = function():void
         {
            _isAutoCopyActLink = !_isAutoCopyActLink;
            setFrame("spAutoCopy.mc",_isAutoCopyActLink ? 2 : 1);
            setAutoCopy(_isAutoCopyActLink);
         };
         map["btnTest"] = function():void
         {
            try
            {
               ClickEffectHelper.doAuto(inputText.text);
            }
            catch(e:*)
            {
               NewDialog.showFailMessage("无效链接");
            }
         };
         map["btnUndoExcel"] = function():void
         {
            var _loc2_:* = undefined;
            var _loc1_:Array = [];
            for(_loc2_ in _undoActInfos)
            {
               _loc1_.push(_undoActInfos[_loc2_]);
            }
            if(_loc1_.length <= 0)
            {
               NewDialog.showFailMessage("未选择要撤销的活动");
               return;
            }
            // (the export to a spreadsheet is left out)
         };
         map["btnCleanUdoActList"] = function():void
         {
            diposeDictionary(_undoActInfos);
            _pageCompoentStrategy.updateCurrentPage();
         };
         map["~T~btnOpenAct"] = function(param1:*):void
         {
            var _loc2_:DisplayObject = getParentNameStartWith(param1,SP_ACT_PREFIX);
            var _loc3_:String = _loc2_.name.split("_")[1];
            var _loc4_:NewActivityConfigInfo = NewActivityConfigReader.instance.getActivityByName(_loc3_);
            if(isForbidden(_loc4_))
            {
               NewDialog.showFailMessage("该活动开发做特殊用途，产品测试忽略！");
            }
            else
            {
               ClickEffectHelper.doAuto(_loc4_.copyLink);
               if(_isAutoCopyActLink)
               {
                  copyWords(_loc4_.copyLink);
               }
               appendToHistory(_loc3_);
            }
            if(_xDown)
            {
               return;
            }
            setVisible(_spActContainer,false);
            setVisible("btnCopy",_curPageActInfos.length > 0 && _spActContainer.visible);
            setVisible("spPageComp",_spActContainer.visible && _pageCompoentStrategy.pageComponent.getTotalPage > 1);
         };
         map["~T~btnJumpSceneObject"] = function(param1:*):void
         {
            ModalDialogManager.getInstance().clearAll();
            var _loc2_:DisplayObject = getParentNameStartWith(param1,SP_ACT_PREFIX);
            var _loc3_:String = _loc2_.name.split("_")[1];
            InteractUtil.addGuideArrowByKey(_loc3_);
         };
         map["~T~mcOnlineState"] = function(param1:*):void
         {
            var _loc2_:DisplayObject = getParentNameStartWith(param1,SP_ACT_PREFIX);
            var _loc3_:String = _loc2_.name.split("_")[1];
            var _loc4_:Boolean = Boolean(_newactivityService.hasActivityConfig(_loc3_));
            _newactivityService.setActOnlineState(_loc3_,!_loc4_);
            setFrame(param1,!_loc4_ ? 1 : 2);
         };
         map["~T~mcUndo"] = function(param1:*):void
         {
            var _loc2_:DisplayObject = getParentNameStartWith(param1,SP_ACT_PREFIX);
            var _loc3_:String = _loc2_.name.split("_")[1];
            if(checkIsInUndoActList(_loc3_))
            {
               cancelUndoAct(_loc3_);
               setFrame(param1,1);
            }
            else
            {
               addUndoActList(_loc3_);
               setFrame(param1,2);
            }
         };
      }
      
      private function display() : void
      {
         x = 0;
         var _loc1_:SimpleButton = getChild("btnDisplay");
         _loc1_.x = _loc1_.width / 2;
         _loc1_.scaleX = Math.abs(_loc1_.scaleX);
         this.isHide = false;
         LocalStore.setValue(DISPLAY_KEY,true,UserInfo.userName);
      }
      
      private function hide() : void
      {
         x = -960;
         var _loc1_:SimpleButton = getChild("btnDisplay");
         _loc1_.x = 960 + _loc1_.width / 2;
         _loc1_.scaleX = -Math.abs(_loc1_.scaleX);
         this.isHide = true;
         LocalStore.setValue(DISPLAY_KEY,false,UserInfo.userName);
      }
      
      private function loadAs3XlsLib(param1:Function) : void
      {
         var callback:Function = param1;
         ProgressFullSprite.show();
         ResScheduler.getResource("library_dbg/as3xls",function(param1:Sprite):*
         {
            ProgressFullSprite.close();
            InteractUtil.applyCallback(callback);
         });
      }
      
      private function onReset() : void
      {
         setFrame("spSearch.mcSearch",1);
         this.inputText.text = this.START_TIPS_TEXT;
         LoaderContainer.instance.stage.focus = null;
         this.backAfterSearch();
      }
      
      private function backAfterSearch() : void
      {
         var _loc1_:Array = NewActivityConfigReader.instance.version2ActivityListMap[this._currentVersion];
         this._pageCompoentStrategy.updateData(this.filterActInfos(_loc1_),1,true,this._currentVersion);
      }
      
      private function onSearch() : void
      {
         var _loc1_:String = this.inputText.text;
         if(_loc1_ == this.START_TIPS_TEXT || _loc1_ == "")
         {
            LoaderContainer.instance.stage.focus = null;
            return;
         }
         this.search(_loc1_);
      }
      
      private function onInputChange(param1:Event) : void
      {
         var _loc2_:* = this.inputText.text;
         if(_loc2_ == this.START_TIPS_TEXT)
         {
            return;
         }
         this.search(_loc2_);
      }
      
      private function search(param1:*) : void
      {
         if(param1 == "")
         {
            setFrame("spSearch.mcSearch",1);
         }
         else
         {
            setFrame("spSearch.mcSearch",2);
         }
         var _loc2_:Array = this.getActInfosBySearchStr(param1);
         this._pageCompoentStrategy.updateData(this.filterActInfos(_loc2_),1,true,SEARCH_RESULT);
         setVisible(this._spActContainer,true);
      }
      
      private function getActInfosBySearchStr(param1:*) : Array
      {
         var _loc3_:NewActivityConfigInfo = null;
         var _loc2_:Array = [];
         for each(_loc3_ in NewActivityConfigReader.instance.allActivityMap)
         {
            if(_loc3_.matchWords.indexOf(param1) != -1 || _loc3_.activityName.indexOf(param1) != -1 || _loc3_.desc.indexOf(param1) != -1)
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      private function onFocusIn(param1:FocusEvent) : void
      {
         if(this.inputText.text == this.START_TIPS_TEXT)
         {
            this.inputText.text = "";
         }
      }
      
      private function onFocusOut(param1:FocusEvent) : void
      {
         if(this.inputText.text == "")
         {
            this.inputText.text = this.START_TIPS_TEXT;
         }
      }
      
      private function initPageComponentStrategy() : void
      {
         var _loc1_:Array = NewActivityConfigReader.instance.version2ActivityListMap[this._currentVersion];
         this._pageCompoentStrategy = new PageComponentStrategy(this.filterActInfos(_loc1_),this.onChangeUpdateFun,this.pageNum);
         this._pageCompoentStrategy.init(getChild("spPageComp"));
      }
      
      override protected function addToStage() : void
      {
         var displayValue:Boolean;
         var self:* = undefined;
         LayerManager.stage.addChild(this);
         displayValue = Boolean(LocalStore.getValue(DISPLAY_KEY,UserInfo.userName));
         if(displayValue == null || displayValue)
         {
            this.display();
         }
         else
         {
            this.hide();
         }
         self = this;
         if(GodMode.isOn())
         {
            LayerManager.stage.addEventListener(KeyboardEvent.KEY_DOWN,function(param1:KeyboardEvent):*
            {
               if(param1.ctrlKey && param1.shiftKey && param1.keyCode == Keyboard.X)
               {
                  if(!_xDown && isHide)
                  {
                     display();
                     setVisible(_spActContainer,false);
                     (getChild([self,KEY_HISTORY]) as InteractiveObject).dispatchEvent(new MouseEvent(MouseEvent.CLICK));
                     _xDown = true;
                  }
               }
            });
            LayerManager.stage.addEventListener(KeyboardEvent.KEY_UP,function(param1:KeyboardEvent):*
            {
               if(param1.keyCode == Keyboard.X)
               {
                  if(_xDown)
                  {
                     hide();
                  }
                  _xDown = false;
               }
            });
            LayerManager.stage.focus = LayerManager.stage;
         }
      }
      
      private function initSpActVec() : void
      {
         var _loc2_:Sprite = null;
         this._spActVec = new Vector.<Sprite>(this.pageNum + 1);
         this._spActContainer = getChild("spActContainer");
         var _loc1_:int = 0;
         while(_loc1_ < this._spActVec.length)
         {
            this._spActVec[_loc1_] = this.newActUnit();
            _loc2_ = getChild("spAct_0");
            this._spActVec[_loc1_].x = _loc2_.x + Math.floor(_loc1_ / this.rowNum) * (_loc2_.width + GAP);
            this._spActVec[_loc1_].y = _loc2_.y + (GAP + this._spActVec[_loc1_].height) * (_loc1_ % this.rowNum);
            this._spActContainer.addChild(this._spActVec[_loc1_]);
            _loc1_++;
         }
         this._spActContainer.x = 0;
         this._spActContainer.y = 0;
         setVisible(this._spActContainer,false);
      }
      
      private function newActUnit() : Sprite
      {
         var _loc1_:Sprite = InstanceUtil.getInstance("mmo.newactivity.versionoverview.ActUnitRes",ApplicationDomain.currentDomain);
         setButtonMode(_loc1_,true);
         return _loc1_;
      }
      
      private function setAct(param1:Sprite, param2:NewActivityConfigInfo) : void
      {
         setText([param1,"txtDesc"],param2.desc);
         setVisible([param1,"spTagWorld"],param2.type == "world");
         setVisible([param1,"spFrame"],!this.mayBeTabAct(param2));
         param1.name = this.SP_ACT_PREFIX + param2.activityName;
         setVisible([param1,"btnJumpSceneObject"],NewActivityConfigReader.instance.getSceneObjectInfoByName(param2.activityName) != null);
         setFrame([param1,"mcOnlineState"],this._newactivityService.hasActivityConfig(param2.activityName) ? 1 : 2);
         var _loc3_:Boolean = this.checkIsInUndoActList(param2.activityName);
         setFrame([param1,"mcUndo"],_loc3_ ? 2 : 1);
      }
      
      private function getVersions() : Array
      {
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc1_:Array = [];
         var _loc2_:Object = NewActivityConfigReader.instance.version2ActivityListMap;
         for(_loc3_ in _loc2_)
         {
            _loc1_.push(_loc3_);
         }
         _loc1_.sort(Array.DESCENDING);
         _loc4_ = Math.min(MAX_SHOW_VERSION_NUM,_loc1_.length);
         _loc1_.splice(_loc4_,_loc1_.length - _loc4_);
         _loc1_.push(_loc1_.shift());
         _loc1_.unshift(KEY_HISTORY);
         return _loc1_;
      }
      
      private function generateVersionTab() : void
      {
         var self:* = undefined;
         this._spVersionVec = new Vector.<Sprite>();
         self = this;
         this._versions.forEach(function(param1:String, param2:int, param3:*):*
         {
            _spVersionVec[param2] = newVersionUnitAndSet(param1);
            updateVersionTabPos(param1,param2);
            self.addChild(_spVersionVec[param2]);
         });
         setVisible("spVersion_0",false);
         this.setbtnExcelPos(this._spVersionVec[0].x,this._spVersionVec[0].y + this._spVersionVec[0].height);
      }
      
      private function updateVersionTabPos(param1:String, param2:int) : void
      {
         var _loc3_:Sprite = getChild("spVersion_0");
         var _loc4_:Sprite = this._spVersionVec[param2];
         _loc4_.x = _loc3_.x;
         var _loc5_:int = -1;
         var _loc6_:int = 0;
         while(_loc6_ < this._versions.length)
         {
            if(this._currentVersion == this._versions[_loc6_])
            {
               _loc5_ = _loc6_;
               break;
            }
            _loc6_++;
         }
         if(param2 > _loc5_)
         {
            _loc4_.y = _loc3_.y + (GAP + _loc3_.height) * param2 + VERSION_GAP;
         }
         else
         {
            _loc4_.y = _loc3_.y + (GAP + _loc3_.height) * param2;
         }
      }
      
      private function setbtnExcelPos(param1:Number, param2:Number) : void
      {
         setPos("btnExcel",param1,param2);
         this.res.addChild(getChild("btnExcel"));
      }
      
      private function isForbidden(param1:NewActivityConfigInfo) : Boolean
      {
         return param1.link == "NULL";
      }
      
      private function mayBeTabAct(param1:NewActivityConfigInfo) : Boolean
      {
         return param1.desc.toLowerCase().indexOf("tab") != -1;
      }
      
      private function filterActInfos(param1:Array) : Array
      {
         var _loc4_:NewActivityConfigInfo = null;
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         for each(_loc4_ in param1)
         {
            if(!this.isForbidden(_loc4_))
            {
               if(this.mayBeTabAct(_loc4_))
               {
                  _loc3_.push(_loc4_);
               }
               else
               {
                  _loc2_.push(_loc4_);
               }
            }
         }
         return [].concat(_loc2_).concat(_loc3_);
      }
      
      private function copyWords(param1:String) : void
      {
         Clipboard.generalClipboard.clear();
         Clipboard.generalClipboard.setData(ClipboardFormats.TEXT_FORMAT,param1);
      }
      
      private function newVersionUnitAndSet(param1:String) : Sprite
      {
         var _loc2_:Sprite = InstanceUtil.getInstance("mmo.newactivity.versionoverview.VersionUnitRes",ApplicationDomain.currentDomain);
         setText([_loc2_,"txtDesc"],param1);
         _loc2_.name = param1;
         setMouseState(_loc2_,true,false);
         setButtonMode(_loc2_,true);
         bind(_loc2_,MouseEvent.CLICK,this.onClickVersion);
         return _loc2_;
      }
      
      private function getHistoryInfos() : Array
      {
         var retArr:Array;
         var i:int;
         this.initHistoryActNameQueue();
         retArr = [];
         i = 0;
         while(i < this._historyActNameQueue.length)
         {
            try
            {
               retArr.push(NewActivityConfigReader.instance.getActivityByName(this._historyActNameQueue[i],false));
            }
            catch(e:*)
            {
            }
            i++;
         }
         return retArr;
      }
      
      private function initHistoryActNameQueue() : void
      {
         var _loc1_:Object = null;
         if(this._historyActNameQueue == null)
         {
            _loc1_ = LocalStore.getValue("newactivity_versionoverview_history",UserInfo.userName);
            if(_loc1_ != null)
            {
               this._historyActNameQueue = _loc1_.toString().split(",");
            }
            else
            {
               this._historyActNameQueue = [];
            }
         }
      }
      
      private function appendToHistory(param1:String) : void
      {
         this.initHistoryActNameQueue();
         var _loc2_:int = this._historyActNameQueue.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._historyActNameQueue.splice(_loc2_,1);
         }
         this._historyActNameQueue.unshift(param1);
         if(this._historyActNameQueue.length >= MAX_HISTORY)
         {
            this._historyActNameQueue.pop();
         }
         if(this._currentVersion == KEY_HISTORY)
         {
            this._pageCompoentStrategy.updateCurrentPage();
         }
         LocalStore.setValue("newactivity_versionoverview_history",this._historyActNameQueue.join(","),UserInfo.userName);
      }
      
      private function onClickVersion(param1:MouseEvent) : void
      {
         var activityConfigInfos:Array = null;
         var evt:MouseEvent = param1;
         var target:Sprite = evt.target as Sprite;
         var version:String = target.name;
         if(this._currentVersion != version)
         {
            activityConfigInfos = version == KEY_HISTORY ? this.getHistoryInfos() : NewActivityConfigReader.instance.version2ActivityListMap[version];
            this._pageCompoentStrategy.updateData(this.filterActInfos(activityConfigInfos),1,true,version);
            this._currentVersion = version;
            if(this._pageCompoentStrategy.pageComponent.getTotalPage > 1)
            {
               setVisible("spPageComp",true);
            }
            else
            {
               setVisible("spPageComp",false);
            }
            setVisible(this._spActContainer,true);
         }
         else
         {
            setVisible(this._spActContainer,!this._spActContainer.visible);
            setVisible("btnCopy",this._curPageActInfos.length > 0 && this._spActContainer.visible);
            setVisible("spPageComp",this._spActContainer.visible && this._pageCompoentStrategy.pageComponent.getTotalPage > 1);
         }
         this._versions.forEach(function(param1:String, param2:int, param3:*):*
         {
            updateVersionTabPos(param1,param2);
         });
         this.setbtnExcelPos(target.x,target.y + target.height);
      }
      
      private function onChangeUpdateFun(param1:Array) : void
      {
         var showDataArr:Array = param1;
         this._spActVec.forEach(function(param1:Sprite, param2:int, param3:*):*
         {
            if(param1 == null)
            {
               return;
            }
            var _loc4_:* = param2 >= showDataArr.length || showDataArr[param2] == null;
            setVisible(param1,!_loc4_);
            if(!_loc4_)
            {
               setPos("btnCopy",param1.x + 118,param1.y + param1.height + GAP * 5);
               setAct(param1,showDataArr[param2]);
            }
         });
         this._curPageActInfos = showDataArr.concat();
         setVisible("btnCopy",showDataArr.length > 0 && this._spActContainer.visible);
      }
      
      override protected function dispose() : void
      {
         super.dispose();
      }
      
      private function checkIsInUndoActList(param1:String) : Boolean
      {
         return this._undoActInfos.hasOwnProperty(param1);
      }
      
      private function cancelUndoAct(param1:String) : void
      {
         this._undoActInfos[param1] = null;
         delete this._undoActInfos[param1];
      }
      
      private function addUndoActList(param1:String) : void
      {
         var _loc2_:NewActivityConfigInfo = null;
         if(this.checkIsInUndoActList(param1))
         {
            NewDialog.showFailMessage("已经加入过了");
         }
         else
         {
            _loc2_ = NewActivityConfigReader.instance.getActivityByName(param1);
            this._undoActInfos[param1] = {
               "desc":_loc2_.desc,
               "actName":param1
            };
         }
      }
      
      private function diposeDictionary(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         for(_loc2_ in param1)
         {
            param1[_loc2_] = null;
            delete param1[_loc2_];
         }
      }
   }
}

