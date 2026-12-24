// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   import avmplus.getQualifiedClassName;
   import com.adobe.utils.StringUtil;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.GRichTextField;
   import com.fairygui.GTextField;
   import com.fairygui.RelationType;
   import com.fairygui.text.LinkButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.setTimeout;
   import mmo.common.DisplayUtil;
   import mmo.common.aoqi.core.AQGComponent;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.core.AQGPanelSafe;
   import mmo.common.aoqi.helper.BasePanelChecker;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.helper.ActUtil;
   import mmo.common.redpoint.RedPointEvent;
   import mmo.common.redpoint.RedPointManager;
   import mmo.common.utils.dt.easyview.XList;
   import mmo.common.utils.dt.wrapper.DOWrapper;
   import mmo.common.utils.dt.wrapper.DOWrapperElement;
   import mmo.config.ConfigReader;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.play.globalfunctions.V2A;
   import mmo.play.globalfunctions.forSvc;
   import mmo.util.emulator.TabEmulator;
   
   public class AQGTabFrameContainer extends AQGPanelSafe
   {
      
      protected var _tabHost:NewTabHost;
      
      protected var _tab:TabEmulator;
      
      protected var _selectedTabId:int = -1;
      
      protected var _showingTabDefines:Vector.<AQTabDefine>;
      
      protected var _handleContent:AQTabHandleContent;
      
      protected var _clsNamePrefix:String;
      
      private var _constructTabsParams:AQConstructTabsParams;
      
      private var _closeFlag:Boolean = false;
      
      private var _contextFuncMap:Object = null;
      
      private var _invalidateFunc:Function = null;
      
      private var _xList:XList = null;
      
      private var _subContainersMap:HashMap = new HashMap();
      
      public function AQGTabFrameContainer(param1:*, param2:String = "")
      {
         super(param1,param2);
         var _loc3_:Array = param2.split(".");
         this._clsNamePrefix = _loc3_.splice(0,_loc3_.length - 1).join(".");
      }
      
      public function buildTab(param1:AQConstructTabsParams) : AQGTabFrameContainer
      {
         this._constructTabsParams = param1;
         return this;
      }
      
      private function get tabArray() : Array
      {
         return this._constructTabsParams.getTabArray();
      }
      
      private function get defaultTabId() : int
      {
         return this._constructTabsParams.defaultTabId;
      }
      
      private function get tabButtonCls() : String
      {
         return this._constructTabsParams.tabButtonCls || (StringUtil.isNullOrEmpty(this._clsNamePrefix) ? "TabButton" : this._clsNamePrefix + ".TabButton");
      }
      
      override protected function needDelayDisposeDomain() : Boolean
      {
         return true;
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.initTabContainer();
         var _loc1_:String = getQualifiedClassName(this);
         _loc1_ = _fileOwnerName;
         this._handleContent = new AQTabHandleContent(this.tabArray,_loc1_ + this._constructTabsParams.redPointKeyScramblingForClickOnce);
         this._showingTabDefines = this._handleContent.getshowingAQTabDefine();
         this._selectedTabId = this._handleContent.getSelectedTabId(this.defaultTabId);
      }
      
      final override protected function initBaseComponents() : void
      {
         super.initBaseComponents();
         this.initCopyLink();
         this.initTabHost();
         this.updateRedPts();
      }
      
      private function initCopyLink() : void
      {
         var panelScale:Point;
         var funcGetSelectedTabId:Function;
         var funcCheckRTextDown:Function;
         var rText:GRichTextField = null;
         if(!ConfigReader.instance.debug)
         {
            return;
         }
         panelScale = new Point(this.scaleX,this.scaleY);
         rText = new GRichTextField();
         funcGetSelectedTabId = function():int
         {
            return _selectedTabId;
         };
         funcCheckRTextDown = function(param1:MouseEvent):Boolean
         {
            if(!(param1.target is LinkButton) || (param1.target as LinkButton).parent == null || (param1.target as LinkButton).parent.parent == null)
            {
               return false;
            }
            return (param1.target as LinkButton).parent.parent == rText.displayObject;
         };
         rText.text = CopyLinkLogic.HYPER_LINK_TEXT;
         rText.fontSize = 14;
         rText.x = 930;
         rText.y = 640 - 20;
         rText.color = 16711680;
         addChild(rText);
         CopyLinkLogic.handle(rText,this,panelScale,this._constructTabsParams.panelOpeningParam,this.displayObject,funcGetSelectedTabId,funcCheckRTextDown,this._constructTabsParams.panelOpeningPrefixCreateFunc);
      }
      
      protected function initTabHost() : void
      {
         var defaultTabIndex:int = this._handleContent.getArrayIndexByTabId(this._showingTabDefines,this._selectedTabId);
         var spTabHost:GComponent = getChildEx("spTabHost_S");
         if(spTabHost != null)
         {
            this._tab = new TabEmulator(spTabHost);
            this._tab.selectHandler = function(param1:int):void
            {
               onClickMcCheck(param1);
               onTabChangedFun(param1);
            };
            this._tab.selectedIndex = defaultTabIndex;
            if(spTabHost.scrollPane != null)
            {
               spTabHost.scrollPane.scrollToView(getChildEx("spTabHost_S.item" + defaultTabIndex));
            }
         }
         else
         {
            if((spTabHost = getChildEx(["spTabHost","spTabHostCore"])) == null)
            {
               spTabHost = getChildEx(["spTabHost"]);
            }
            if(this._xList == null)
            {
               this.adjustTabHost(spTabHost);
            }
            this._tabHost = new NewTabHost(spTabHost,this._showingTabDefines.length,defaultTabIndex,this.onTabChangedFun,this.onTabCheckFun);
            this._tabHost.onClickMcCheck = this.onClickMcCheck;
            if(spTabHost.scrollPane != null)
            {
               spTabHost.scrollPane.scrollToView(getChildEx([spTabHost,"tab" + defaultTabIndex]));
            }
            if(this._xList != null)
            {
               this._xList.clickHelperOuter = this._tabHost.getClickHelper();
            }
         }
         this._tabHost.setAnyThing({
            "tab[I].btnTab":V2A(this._showingTabDefines).map(function(param1:AQTabDefine, ... rest):*
            {
               return {
                  "enabled":param1.isOnline,
                  "disabledTips":param1.comingSoonTips
               };
            }),
            "tab[I].mcCheck":V2A(this._showingTabDefines).map(function(param1:AQTabDefine, ... rest):*
            {
               return param1.isOnline;
            })
         });
      }
      
      private function onClickMcCheck(param1:int) : void
      {
         if(this._showingTabDefines[param1].id == this._handleContent.getRememberTabId())
         {
            this._handleContent.setRememberTabId(-1);
         }
         else
         {
            this._handleContent.setRememberTabId(this._showingTabDefines[param1].id);
         }
         this.updateRedPts();
      }
      
      private function adjustTabHost(param1:GComponent) : void
      {
         var startPt:Point = null;
         var delX:Number = NaN;
         var delY:Number = NaN;
         var isVertical:Boolean = false;
         var spTabHost:GComponent = param1;
         var tab0:GComponent = getChildEx([spTabHost,"tab0"]);
         var tab1:GComponent = getChildEx([spTabHost,"tab1"]);
         if(Boolean(tab0) && Boolean(tab1))
         {
            startPt = new Point(tab0.x,tab0.y);
            delX = Math.abs(tab0.x - tab1.x);
            delY = Math.abs(tab0.y - tab1.y);
            isVertical = delX < 2 && delY > 10;
            if(!StringUtil.isNullOrEmpty(this.tabButtonCls) && Boolean(domainC.hasDefinition(this.tabButtonCls + this._showingTabDefines[0].resId,_fileOwnerName)))
            {
               this.removeAllTabs(spTabHost);
               if(isVertical)
               {
                  this._showingTabDefines.forEach(function(param1:AQTabDefine, param2:int, ... rest):*
                  {
                     var _loc4_:GComponent = getMcTab(param1);
                     _loc4_.x = startPt.x;
                     _loc4_.y = startPt.y + param2 * delY;
                     _loc4_.name = "tab" + param2;
                     spTabHost.addChild(_loc4_);
                  });
               }
               else
               {
                  this._showingTabDefines.forEach(function(param1:AQTabDefine, param2:int, ... rest):*
                  {
                     var _loc4_:GComponent = getMcTab(param1);
                     _loc4_.x = startPt.x + param2 * delX;
                     _loc4_.y = startPt.y;
                     _loc4_.name = "tab" + param2;
                     spTabHost.addChild(_loc4_);
                  });
               }
            }
         }
      }
      
      private function removeAllTabs(param1:GComponent) : void
      {
         var _loc3_:GComponent = null;
         var _loc2_:int = 0;
         while(true)
         {
            _loc3_ = getChildEx([param1,"tab" + _loc2_]);
            if(_loc3_ == null)
            {
               break;
            }
            DisplayUtil.stopAndRemove(_loc3_);
            _loc2_++;
         }
      }
      
      private function getMcTab(param1:AQTabDefine) : GComponent
      {
         var name:String = null;
         var backSp:Sprite = null;
         var back:GObject = null;
         var text:String = null;
         var textField:GTextField = null;
         var tabDefine:AQTabDefine = param1;
         var tabObj:GComponent = this.getMcTabOrigin(tabDefine);
         if(ConfigReader.instance.debug)
         {
            name = "__debug__id__";
            if(tabObj.getChild(name) == null)
            {
               backSp = new Sprite();
               back = new GObject(backSp);
               text = tabDefine.id + tabDefine.flag;
               back.touchable = false;
               back.y = 2;
               tabObj.addChild(back);
               textField = new GTextField();
               textField.touchable = false;
               textField.fontSize = 14;
               textField.color = 16777215;
               textField.name = name;
               textField.text = text;
               tabObj.addChild(textField);
               setTimeout(function():*
               {
                  var _loc1_:Point = null;
                  backSp.graphics.beginFill(0);
                  backSp.graphics.drawRect(0,0,textField.textWidth,16);
                  backSp.graphics.endFill();
                  if(textField.displayObject != null && textField.displayObject.stage != null)
                  {
                     _loc1_ = textField.localToGlobal(0,0);
                     if(_loc1_.x < 0)
                     {
                        textField.x = -_loc1_.x + 2;
                        back.x = -_loc1_.x + 2;
                     }
                  }
               },1);
            }
         }
         return tabObj;
      }
      
      private function getMcTabOrigin(param1:AQTabDefine) : GComponent
      {
         var tabDefine:AQTabDefine = param1;
         var newButtonObj:* = function():GComponent
         {
            var _loc1_:String = tabButtonCls + tabDefine.resId;
            if(domainC.hasDefinition(_loc1_,_fileOwnerName))
            {
               return domainC.newObj(_loc1_,_fileOwnerName);
            }
            if(domainC.hasDefinition(_loc1_ = tabButtonCls + "Default",_fileOwnerName))
            {
               return domainC.newObj(_loc1_,_fileOwnerName);
            }
            throw new Error("No tab button res, id: " + tabDefine.id + ", resId: " + tabDefine.resId);
         };
         if(tabDefine.isOnline)
         {
            return newButtonObj();
         }
         if(tabDefine.useDefaultComingSoon)
         {
            if(domainC.hasDefinition(this.tabButtonCls + "ComingSoon",_fileOwnerName))
            {
               return domainC.newObj(this.tabButtonCls + "ComingSoon",_fileOwnerName);
            }
            throw new Error("No ComingSoon tab button res, id: " + tabDefine.id + ", resId: " + tabDefine.resId);
         }
         return newButtonObj();
      }
      
      public function switchTabNow(param1:int) : void
      {
         var _loc2_:int = this._handleContent.getArrayIndexByTabId(this._showingTabDefines,param1);
         if(Boolean(this._tabHost))
         {
            this._tabHost.setSelected(_loc2_);
         }
         else if(Boolean(this._tab))
         {
            this._tab.selectedIndex = _loc2_;
         }
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["~I~btnSwitchTab_[0-9]+"] = function(param1:int):*
         {
            switchTabNow(param1);
         };
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         bind(RedPointManager.instance,RedPointEvent.RPE_NodeUpdated,this.onRedPointNodeUpdated);
      }
      
      private function onRedPointNodeUpdated(param1:RedPointEvent) : void
      {
         var evt:RedPointEvent = param1;
         this._showingTabDefines.forEach(function(param1:AQTabDefine, ... rest):*
         {
            if(param1.redPointConfigNode == evt.params["idE"])
            {
               updateRedPts();
            }
         });
      }
      
      private function updateRedPts() : void
      {
         if(Boolean(this._tabHost))
         {
            this._tabHost.setAnyThing({
               "tab[I].spRedPt":V2A(this._showingTabDefines).map(function(param1:AQTabDefine, ... rest):*
               {
                  return isTabRed(param1);
               }),
               "tab[I].mcCheck":V2A(this._showingTabDefines).map(function(param1:AQTabDefine, ... rest):*
               {
                  return _handleContent.getRememberTabId() == param1.id ? 2 : 1;
               })
            });
            this._tabHost.setAnyThing({"tab[I].mcCheck":V2A(this._showingTabDefines).map(function(param1:AQTabDefine, ... rest):*
            {
               return {
                  "buttonMode":param1.id != _handleContent.getRememberTabId(),
                  "mouseChildren":false
               };
            })});
         }
      }
      
      protected function isTabRed(param1:AQTabDefine) : Boolean
      {
         return param1.isOnline && this._handleContent.getIsTabRed(param1.id);
      }
      
      private function acceptInnerTab(param1:GComponent, param2:*) : void
      {
         var container:GComponent = param1;
         var innerTab:* = param2;
         if(innerTab is AQInnerTabPanel || innerTab is AQGInnerTabPanel)
         {
            innerTab.then(function():*
            {
               var _loc1_:AQGPanel = null;
               if(_closeFlag)
               {
                  return;
               }
               setTheChild(container,{
                  "child":innerTab,
                  "key":"TAB" + _selectedTabId
               });
               if(innerTab is AQGInnerTabPanel)
               {
                  innerTab.scaleX = innerTab.scaleY = 1;
               }
               else if(innerTab is AQInnerTabPanel)
               {
                  _loc1_ = BasePanelChecker.findFirstParentBelongToType(container,AQGPanel);
                  innerTab.scaleX = 1 / _loc1_.scaleX;
                  innerTab.scaleY = 1 / _loc1_.scaleY;
               }
            });
            innerTab.show();
         }
         else
         {
            if(!(innerTab is AQGComponent))
            {
               throw new Error("innerTabCls 类型不支持！");
            }
            AQGComponent(innerTab).load();
            setTheChild(container,{
               "child":innerTab,
               "key":"TAB" + this._selectedTabId
            });
            innerTab.setSize(container.width,container.height);
            innerTab.addRelation(container,RelationType.Size);
         }
      }
      
      private function acceptNewAct(param1:GComponent, param2:AQTabDefine, param3:Function, param4:Function) : void
      {
         var actLoadingBreakFunc:Array = null;
         var prop:* = undefined;
         var contextFuncMapRoot:Object = null;
         var container:GComponent = param1;
         var tabDefine:AQTabDefine = param2;
         var isForMe:Function = param3;
         var prepareInvalidation:Function = param4;
         var newActSvc:INewActivityService = forSvc(INewActivityService);
         var actParams:Object = this.getShowTabParams(tabDefine);
         if(actParams != null && actParams.hasOwnProperty("action") && this._contextFuncMap != null)
         {
            actLoadingBreakFunc = [null];
            prepareInvalidation();
            actParams = {};
            for(prop in tabDefine.actParams)
            {
               actParams[prop] = tabDefine.actParams[prop];
            }
            contextFuncMapRoot = {
               "__setActLoadingBreakFunc":function(param1:Function):void
               {
                  actLoadingBreakFunc[0] = param1;
               },
               "breakActLoading":function():void
               {
                  if(actLoadingBreakFunc[0] != null)
                  {
                     actLoadingBreakFunc[0]();
                     actLoadingBreakFunc[0] = null;
                  }
               },
               "isForMe":isForMe,
               "getMyDefine":function():AQTabDefine
               {
                  return tabDefine;
               }
            };
            actParams["context"] = AQTabContext.newInstance(contextFuncMapRoot,this._contextFuncMap);
         }
         if(tabDefine.actType == AQTabDefine.AQGComponent_ACT_TYPE)
         {
            newActSvc.loadAndInitNormalActivity(tabDefine.actName,container,tabDefine.actSilent);
         }
         else
         {
            newActSvc.loadActInContainer(container,tabDefine.actName,actParams,tabDefine.matchPanelClsName,tabDefine.actSilent);
         }
      }
      
      protected function getShowTabParams(param1:AQTabDefine) : Object
      {
         return param1.actParams;
      }
      
      protected function onTabChangedFun(param1:int) : void
      {
         var tabDefine:AQTabDefine;
         var spTabHost:*;
         var container:GComponent = null;
         var innerTab:* = undefined;
         var invalidFlagW:Array = null;
         var selectedTabId:int = 0;
         var isForMe:Function = null;
         var prepareInvalidation:Function = null;
         var spRedPt:GObject = null;
         var selectedIndex:int = param1;
         if(this._showingTabDefines.length == 0)
         {
            return;
         }
         if(iHelper.isVeryTiredWithTips())
         {
            return;
         }
         tabDefine = this._showingTabDefines[selectedIndex];
         this._selectedTabId = tabDefine.id;
         container = this.findMatchingContainer(tabDefine);
         if(tabDefine.handle == null)
         {
            if(this._invalidateFunc != null)
            {
               this._invalidateFunc.call(null);
               this._invalidateFunc = null;
            }
            this.checkClearContainer(container);
         }
         this.switchSubTab(tabDefine);
         if(!this.hasVisited(tabDefine))
         {
            if(tabDefine.innerTabCls != null)
            {
               if(this._closeFlag)
               {
                  return;
               }
               innerTab = tabDefine.innerTabClsParams != null ? new tabDefine.innerTabCls(tabDefine.innerTabClsParams) : new tabDefine.innerTabCls();
               this.acceptInnerTab(container,innerTab);
            }
            else if(tabDefine.handle != null)
            {
               if(tabDefine.handle is Function)
               {
                  ActUtil.applyCallback(tabDefine.handle);
               }
               else
               {
                  ClickEffectHelper.doAuto(tabDefine.handle);
               }
            }
            else
            {
               invalidFlagW = [false];
               selectedTabId = this._selectedTabId;
               isForMe = function():Boolean
               {
                  return selectedTabId == _selectedTabId && !_closeFlag && !invalidFlagW[0];
               };
               prepareInvalidation = function():void
               {
                  _invalidateFunc = function():*
                  {
                     invalidFlagW[0] = true;
                  };
               };
               if(this._constructTabsParams.innerTabAsyncCreateFunc != null && (tabDefine.actName == null || tabDefine.actName == ""))
               {
                  prepareInvalidation();
                  this._constructTabsParams.innerTabAsyncCreateFunc.call(null,selectedTabId,function(param1:*):*
                  {
                     if(Boolean(isForMe()))
                     {
                        acceptInnerTab(container,param1);
                     }
                  },isForMe);
               }
               else
               {
                  this.acceptNewAct(container,tabDefine,isForMe,prepareInvalidation);
               }
            }
         }
         this._handleContent.sendSurvey(tabDefine);
         spTabHost = getChildEx(["spTabHost","spTabHostCore"]);
         if(spTabHost == null)
         {
            spTabHost = getChildEx(["spTabHost"]);
         }
         if(spTabHost == null)
         {
            spTabHost = getChildEx(["spTabHost_S"]);
         }
         if(spTabHost != null)
         {
            spRedPt = getChildEx([spTabHost,"tab" + selectedIndex,"spRedPt"]);
            if(Boolean(spRedPt))
            {
               this._handleContent.setOnceClickDone(this._selectedTabId);
            }
         }
         if(Boolean(this._tabHost))
         {
            this.updateRedPts();
         }
         if(Boolean(this._xList))
         {
            this._xList.setOffsetByIndexIfOutOfRange(selectedIndex);
         }
      }
      
      protected function onTabCheckFun(param1:int) : Boolean
      {
         var _loc2_:AQTabDefine = this._showingTabDefines[param1];
         return _loc2_.handle == null && _loc2_.isOnline;
      }
      
      override protected function removeListeners() : void
      {
         super.removeListeners();
         this._closeFlag = true;
      }
      
      override protected function onClickClose() : void
      {
         var _loc1_:int = this._handleContent.getArrayIndexByTabId(this._showingTabDefines,this._selectedTabId);
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent(CommonEvent.AQ_TAB_FRAME_CONTAINER_ON_CLOSE,{"tabDefine":this._showingTabDefines[_loc1_]}));
         super.onClickClose();
      }
      
      final protected function prepareContextFuncMap(param1:Object) : void
      {
         this._contextFuncMap = param1;
      }
      
      final protected function useXList(param1:Boolean = true, param2:Function = null, param3:Function = null) : void
      {
         var self:AQGTabFrameContainer = null;
         var dow:DOWrapper = null;
         var dowEle:DOWrapperElement = null;
         var dowTabHostCore:DOWrapperElement = null;
         var itemHeightAbsForNext:Number = NaN;
         var vertical:Boolean = param1;
         var getItemHeightAbsFunc:Function = param2;
         var getItemHeightAbsForNextFunc:Function = param3;
         self = this;
         dow = new DOWrapper();
         dowEle = dow.wrapEmpty();
         dowTabHostCore = dow.wrap(this.getChildEx(["spTabHost","spTabHostCore"]));
         itemHeightAbsForNext = (function():Number
         {
            if(vertical)
            {
               return dowTabHostCore.getChildW("tab1",dowEle).y - dowTabHostCore.getChildW("tab0",dowEle).y;
            }
            return dowTabHostCore.getChildW("tab1",dowEle).x - dowTabHostCore.getChildW("tab0",dowEle).x;
         })();
         dowTabHostCore.getChildW("tab0",dowEle).attachToParent(null).disposeGObject();
         dowTabHostCore.getChildW("tab1",dowEle).attachToParent(null).disposeGObject();
         this._xList = new XList();
         this._xList.itemLength = this._showingTabDefines.length;
         this._xList.clickHelperOuter = this._clickHelper;
         this._xList.panelScale = new Point(this.scaleX,this.scaleY);
         this._xList.targetForMouseEvent = this.res.displayObject;
         this._xList.orientation = vertical ? XList.ORIENTATION_VERTICAL : XList.ORIENTATION_HORIZONTAL;
         this._xList.getItemHeightAbsFunc = function(param1:*, param2:int):*
         {
            if(getItemHeightAbsFunc != null)
            {
               return getItemHeightAbsFunc(param1,param2);
            }
            return vertical ? dowEle.bind(param1).height : dowEle.bind(param1).width;
         };
         this._xList.getItemHeightAbsForNextFunc = function(param1:*, param2:int):*
         {
            if(getItemHeightAbsForNextFunc != null)
            {
               return getItemHeightAbsForNextFunc(param1,param2);
            }
            return itemHeightAbsForNext;
         };
         this._xList.getItemObj = function(param1:int):*
         {
            return self.getMcTab(self._showingTabDefines[param1]);
         };
         this._xList.nameOfItems = dowTabHostCore.name;
         this._xList.prefixOfItem = "tab";
         this._xList.handle(dowTabHostCore.parent,this.res);
         dowTabHostCore.dispose();
      }
      
      private function hasVisited(param1:AQTabDefine) : Boolean
      {
         return param1.isolated && Boolean(this._subContainersMap.containsKey(param1.id)) && (this._subContainersMap.getValue(param1.id) as GComponent).numChildren > 0;
      }
      
      private function switchSubTab(param1:AQTabDefine) : void
      {
         var tabDefine:AQTabDefine = param1;
         if(tabDefine.handle != null)
         {
            return;
         }
         this._subContainersMap.each2(function(param1:*, param2:GComponent):void
         {
            setVisible(param2,param1 == tabDefine.id || param1 == -1 && !_subContainersMap.containsKey(tabDefine.id));
         });
      }
      
      private function initTabContainer() : void
      {
         var _loc1_:GComponent = getChildEx("tabContainer") as GComponent;
         if(Boolean(ConfigReader.instance.debug) && _loc1_ == null)
         {
            throw new Error("No container");
         }
         DisplayUtil.clearContainer(_loc1_);
      }
      
      private function findMatchingContainer(param1:AQTabDefine) : GComponent
      {
         var _loc4_:GComponent = null;
         var _loc2_:GComponent = getChildEx("tabContainer") as GComponent;
         if(_loc2_.scaleX != 1 || _loc2_.scaleY != 1)
         {
            return _loc2_;
         }
         var _loc3_:int = param1.isolated ? param1.id : -1;
         if(!this._subContainersMap.containsKey(_loc3_))
         {
            _loc4_ = new GComponent();
            _loc4_.setSize(_loc2_.width,_loc2_.height);
            this._subContainersMap.add(_loc3_,_loc4_);
            _loc2_.addChild(this._subContainersMap.getValue(_loc3_));
            _loc4_.addRelation(_loc2_,RelationType.Size);
         }
         return this._subContainersMap.getValue(_loc3_);
      }
      
      private function checkClearContainer(param1:GComponent) : void
      {
         if(param1 == this._subContainersMap.getValue(-1) || param1 == getChildEx("tabContainer"))
         {
            DisplayUtil.clearContainer(param1,true);
         }
      }
      
      public function get fileOwnerName() : String
      {
         return _fileOwnerName;
      }
   }
}

