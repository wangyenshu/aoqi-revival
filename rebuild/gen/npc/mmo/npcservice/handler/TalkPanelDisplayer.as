// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.handler
{
   import com.adobe.utils.StringUtil;
   import com.greensock.TweenLite;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import mmo.common.AlignType;
   import mmo.common.DisplayUtil;
   import mmo.common.OrderedObject;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcServiceEvent;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.TaskDefine;
   import mmo.interfaces.user.IUserNameManager;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.npcservice.barrage.TaskBarrageConfig;
   import mmo.npcservice.barrage.event.BarrageEvent;
   import mmo.npcservice.barrage.event.BarrageEventDispatcher;
   import mmo.npcservice.config.NpcConfigLoader;
   import mmo.npcservice.data.ActionHandler;
   import mmo.npcservice.data.ChoiceTextField;
   import mmo.npcservice.data.TalkChoiceInfo;
   import mmo.npcservice.data.TalkContextInfo;
   import mmo.npcservice.data.TalkInfoBase;
   import mmo.npcservice.npc.NpcViewLoader;
   import mmo.npcservice.util.PanelMovieHelper;
   import mmo.npcservice.util.ReplacePattern;
   import mmo.region.Translator;
   
   public class TalkPanelDisplayer extends Sprite implements IDispose
   {
      
      private static var instance:TalkPanelDisplayer;
      
      private static const orgX:Number = 266;
      
      private static const orgY:Number = 475;
      
      private static const jgX:Number = 250;
      
      private static const jgY:Number = 30;
      
      public static var isShown:Boolean = false;
      
      private var _sp:Sprite;
      
      private var _talkContextInfo:TalkContextInfo;
      
      private var _npcId:int;
      
      private var _iconId:int;
      
      private var choiceArr:Array;
      
      private var _npcClicked:int;
      
      private var _isNeedDispatched:Boolean;
      
      private var textContext:TextField;
      
      private var textName:TextField;
      
      private var btnOk:InteractiveObject;
      
      private var btnNext:InteractiveObject;
      
      private var btnSkip:InteractiveObject;
      
      private var spBg:Sprite;
      
      private var npcIcon:Sprite;
      
      private var isFirstShow:Boolean;
      
      private var container:Sprite;
      
      private var contextTxt:String;
      
      private var npcService:INpcService;
      
      private var _lastNpcId:int = -1;
      
      private var _lastIconId:int = -1;
      
      private var _canClickBlankIfOnlyOneChoice:Boolean;
      
      private var _choiceContainer:Sprite;
      
      private var _choiceCount:int;
      
      private var _nameIndex:int;
      
      private var scrollPanel:ScrollPane;
      
      private var _canSkip:Boolean;
      
      public function TalkPanelDisplayer(param1:Sprite, param2:TalkContextInfo, param3:int, param4:int = 0, param5:Boolean = false)
      {
         super();
         this._sp = param1;
         this._talkContextInfo = param2;
         this._npcClicked = param3;
         this._npcId = param3;
         this._nameIndex = param4;
         this._canSkip = param5;
         isShown = true;
         instance = this;
         instance.name = "mmo.npcservice.handler.TalkPanelDisplayer";
         if(this._talkContextInfo != null)
         {
            this._iconId = this._talkContextInfo.iconId;
         }
         else
         {
            this._iconId = 1;
         }
         this.choiceArr = [];
      }
      
      public static function removeDialog() : void
      {
         if(instance != null)
         {
            ModalDialogManager.getInstance().removeModalDialog(instance);
         }
      }
      
      public static function getPanel() : Sprite
      {
         return instance;
      }
      
      private function initComponent() : void
      {
         this.textContext = this._sp["txtContext"];
         this.textContext.autoSize = TextFieldAutoSize.LEFT;
         this.textContext.wordWrap = true;
         this.textContext.mouseEnabled = false;
         this.textContext.mouseWheelEnabled = false;
         this.textName = this._sp["txtName"];
         this.btnOk = this._sp["btnOk"];
         this.spBg = this._sp["spBg"];
         this.btnNext = this._sp["btnnext"];
         this.btnSkip = this._sp["btnSkip"];
         this.btnSkip.visible = this._canSkip;
         this.npcService = ServiceContainer.getService(INpcService) as INpcService;
      }
      
      private function initLisener() : void
      {
         this.btnOk.addEventListener(MouseEvent.CLICK,this.onClickOk);
         this.btnNext.addEventListener(MouseEvent.CLICK,this.onClickNext);
         this.btnSkip.addEventListener(MouseEvent.CLICK,this.onClickSkip);
      }
      
      private function onClickNext(param1:MouseEvent) : void
      {
         this.showNextXml();
      }
      
      private function onClickSkip(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         var dialogCls:Class = ApplicationDomain.currentDomain.getDefinition("mmo.npc.talk.SkipConfirmDialog") as Class;
         NewDialogWithCallback.showCustomDialog(new dialogCls(),function():*
         {
            btnSkip.visible = false;
            removeContainer();
         });
      }
      
      private function replacePlayerName() : void
      {
         var _loc1_:String = null;
         if(this.contextTxt == null)
         {
            return;
         }
         var _loc2_:IUserNameManager = ServiceContainer.instance.getService("UserNameManager") as IUserNameManager;
         _loc1_ = _loc2_.getNickName(UserInfo.userName);
         _loc1_ = "<font color=\'#66CC00\'>" + _loc1_ + "</font>";
         this.contextTxt = Translator.translate(this.contextTxt);
         this.contextTxt = this.contextTxt.replace(ReplacePattern.USERNAME,_loc1_);
      }
      
      public function show(param1:Boolean = false, param2:Boolean = false) : void
      {
         var isSpecialTalk:Boolean = param1;
         var viewBtnOk:Boolean = param2;
         var fun:Function = function(param1:Sprite):void
         {
            ProgressFullSprite.close();
            _sp = param1;
            _sp.x = 0;
            _sp.y = 0;
            initComponent();
            initLisener();
            container = new Sprite();
            addChild(container);
            ModalDialogManager.getInstance().addModalDialogWithChangLayer(instance,AlignType.NONE);
            container.addChild(_sp);
            PanelMovieHelper.setMenuInMovie(_sp);
            isFirstShow = true;
            _canClickBlankIfOnlyOneChoice = true;
            showPanel(isSpecialTalk,viewBtnOk);
            BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.ON_DIALOG_START,{"c":instance}));
         };
         if(!ApplicationDomain.currentDomain.hasDefinition("mmo.npc.talk.NpcTalkPanel"))
         {
            ProgressFullSprite.show(false);
         }
         ResScheduler.getResource("npc/npcservice_res",fun,"mmo.npc.talk.NpcTalkPanel");
      }
      
      private function showPanel(param1:Boolean = false, param2:Boolean = false) : void
      {
         this._isNeedDispatched = true;
         this.clearChoice();
         this.showContext(param1,param2);
      }
      
      private function clearChoice() : void
      {
         while(this.choiceArr.length > 0)
         {
            ChoiceTextField(this.choiceArr[0]).dispose();
            DisplayUtil.stopAndRemove(ChoiceTextField(this.choiceArr[0]).textfieldSprite);
            this.choiceArr.shift();
         }
         this._choiceContainer = null;
      }
      
      private function showNpcIcon() : void
      {
         var domain:ApplicationDomain;
         if(this._npcId == this._lastNpcId && this._iconId == this._lastIconId)
         {
            return;
         }
         this._lastNpcId = this._npcId;
         this._lastIconId = this._iconId;
         domain = new ApplicationDomain(ApplicationDomain.currentDomain);
         NpcViewLoader.instance.loadNpcIcon(this._npcId,this._iconId,domain,function(param1:int, param2:Sprite):void
         {
            if(this != instance)
            {
               return;
            }
            param2.y = 560;
            container.addChild(param2);
            PanelMovieHelper.setIconInMovie(param2);
            if(this.npcIcon != null)
            {
               container.removeChild(this.npcIcon);
            }
            this.npcIcon = param2;
         },this);
      }
      
      private function showContext(param1:Boolean, param2:Boolean) : void
      {
         this.btnOk.visible = this.isFirstShow && param2;
         if(this.isFirstShow && !param1 && (this._talkContextInfo == null || this._talkContextInfo.choiceArr.length == 0) && this.getTaskTalkCount() == 1)
         {
            this._talkContextInfo = new TalkContextInfo(this.getTaskTalk(),this._iconId);
            BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.BEFORE_DIALOG_START,{"key":this.getTaskTalkKey()}));
            this.isFirstShow = false;
            this.showPanel();
            return;
         }
         if(param1)
         {
            this.isFirstShow = false;
         }
         this.contextTxt = this._talkContextInfo == null ? " …………" : this._talkContextInfo.str;
         this._npcId = this._talkContextInfo.npcId == -1 ? this._npcId : this._talkContextInfo.npcId;
         this._iconId = this._talkContextInfo.iconId;
         this.contextTxt = StringUtil.replaceAll(this.contextTxt,"#<#","&lt;");
         this.contextTxt = StringUtil.replaceAll(this.contextTxt,"#>#","&gt;");
         this.textContext.htmlText = this.contextTxt;
         this.textName.text = Translator.translate(NpcConfigLoader.instance.npcMap[this._npcId]).split("#")[0];
         this.spBg.removeEventListener(MouseEvent.CLICK,this.onClickBg);
         if(this._talkContextInfo == null || this._talkContextInfo.choiceArr.length == 0)
         {
            if(!this.spBg.hasEventListener(MouseEvent.CLICK))
            {
               this.spBg.addEventListener(MouseEvent.CLICK,this.onClickBg);
            }
         }
         this.showNpcIcon();
         this.showChoice();
         this.setBtnNext();
         if(this._talkContextInfo != null && this._talkContextInfo.voiceKey != null)
         {
            ActionHandler.instance.doAction(ActionHandler.Voice,this._talkContextInfo.voiceKey);
         }
         else
         {
            ActionHandler.instance.doAction(ActionHandler.VoiceStop,null);
         }
      }
      
      private function setBtnNext() : void
      {
         this._canClickBlankIfOnlyOneChoice = true;
         if(this.btnOk.visible)
         {
            this.btnNext.visible = false;
         }
         if(this._talkContextInfo.choiceArr == null || this._talkContextInfo.choiceArr.length == 0)
         {
            this.btnNext.visible = !this.btnOk.visible;
            if(!this.spBg.hasEventListener(MouseEvent.CLICK))
            {
               this.spBg.addEventListener(MouseEvent.CLICK,this.onClickBg);
            }
         }
         else
         {
            this.btnNext.visible = false;
            if(this._talkContextInfo.choiceArr.length == 1)
            {
               this._canClickBlankIfOnlyOneChoice = false;
               if(this.btnOk.visible == true)
               {
                  if(this._choiceCount > 1)
                  {
                     return;
                  }
               }
               if(!this.spBg.hasEventListener(MouseEvent.CLICK))
               {
                  this.spBg.addEventListener(MouseEvent.CLICK,this.onClickBg);
               }
            }
         }
      }
      
      private function onClickBg(param1:MouseEvent) : void
      {
         if(this._canClickBlankIfOnlyOneChoice == false)
         {
            return;
         }
         this._canClickBlankIfOnlyOneChoice = true;
         this.spBg.removeEventListener(MouseEvent.CLICK,this.onClickBg);
         if(this.btnNext.visible == false && this._talkContextInfo.choiceArr.length == 1)
         {
            this.showNextXml(0);
         }
         else
         {
            this.showNextXml();
         }
      }
      
      private function showChoice() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:ChoiceTextField = null;
         var _loc3_:* = undefined;
         this.choiceArr = [];
         this._choiceContainer = new Sprite();
         this._choiceCount = this._talkContextInfo.choiceArr.length;
         if(this.isFirstShow)
         {
            this._choiceCount += NpcManager.instance.getCurStarterTalk(this._npcClicked).length();
            this._choiceCount += NpcManager.instance.getCurTaskTalk(this._npcClicked).length();
         }
         if(this._talkContextInfo != null)
         {
            _loc1_ = 0;
            while(_loc1_ < this._talkContextInfo.choiceArr.length)
            {
               _loc2_ = new ChoiceTextField(TalkChoiceInfo(this._talkContextInfo.choiceArr[_loc1_]).str,_loc1_,this.showNextXml,TalkChoiceInfo(this._talkContextInfo.choiceArr[_loc1_]).type);
               this.choiceArr.push(_loc2_);
               this.handleChoicePosition(_loc2_.textfieldSprite);
               _loc1_++;
            }
         }
         if(this.isFirstShow)
         {
            _loc3_ = this.addChoice(NpcManager.instance.getCurStarterTalk(this._npcClicked),_loc1_,4);
            this.addChoice(NpcManager.instance.getCurTaskTalk(this._npcClicked),_loc3_,3);
            this.isFirstShow = false;
         }
      }
      
      private function addChoice(param1:OrderedObject, param2:int, param3:int = 1) : int
      {
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:ChoiceTextField = null;
         var _loc4_:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
         for(_loc5_ in param1)
         {
            _loc6_ = _loc5_.split("#");
            _loc7_ = parseInt(String(_loc6_[1]).split("_")[0]);
            _loc8_ = new ChoiceTextField(_loc4_.getTaskStarter(_loc7_).taskName,param2,this.showNextXml,param3);
            this.choiceArr.push(_loc8_);
            this.handleChoicePosition(_loc8_.textfieldSprite);
            param2++;
         }
         return param2;
      }
      
      private function showNextXml(param1:int = -1) : void
      {
         var _loc2_:XML = this.getTalkXml(param1);
         this.dipatchTalkEvent(param1);
         if(_loc2_ == null)
         {
            this.removeContainer();
         }
         else
         {
            if(_loc2_.@npcId != undefined && _loc2_.@npcId != this._npcId && _loc2_.@iconId == undefined)
            {
               this._iconId = 1;
            }
            this._talkContextInfo = new TalkContextInfo(_loc2_,this._iconId);
            this.showPanel(false);
         }
         this.npcService.dispatchEvent(new NpcServiceEvent(NpcServiceEvent.ON_NPC_DIALOG_CHANGE));
      }
      
      private function getTalkXml(param1:int) : XML
      {
         var _loc2_:XML = null;
         var _loc3_:int = 0;
         var _loc4_:OrderedObject = null;
         var _loc5_:XML = null;
         var _loc6_:OrderedObject = null;
         var _loc7_:XML = null;
         if(this._talkContextInfo == null)
         {
            _loc3_ = 0;
         }
         else
         {
            _loc3_ = int(this._talkContextInfo.choiceArr.length);
         }
         if(this._talkContextInfo != null && param1 == -1)
         {
            _loc2_ = this._talkContextInfo.nextXml;
         }
         else if(this._talkContextInfo != null && param1 < this._talkContextInfo.choiceArr.length)
         {
            _loc2_ = this._talkContextInfo.choiceArr[param1].nextXml;
         }
         else
         {
            this._isNeedDispatched = false;
            _loc4_ = NpcManager.instance.getCurStarterTalk(this._npcClicked);
            for each(_loc5_ in _loc4_)
            {
               if(_loc3_ == param1)
               {
                  _loc2_ = this.getXml(_loc5_);
                  break;
               }
               _loc3_++;
            }
            _loc6_ = NpcManager.instance.getCurTaskTalk(this._npcClicked);
            if(_loc2_ == null)
            {
               for each(_loc7_ in _loc6_)
               {
                  if(_loc3_ == param1)
                  {
                     _loc2_ = this.getXml(_loc7_);
                     break;
                  }
                  _loc3_++;
               }
            }
         }
         return _loc2_;
      }
      
      private function getTaskTalkKey() : String
      {
         var _loc2_:String = null;
         var _loc4_:String = null;
         var _loc1_:OrderedObject = NpcManager.instance.getCurStarterTalk(this._npcClicked);
         var _loc5_:int = 0;
         var _loc6_:* = _loc1_;
         for(_loc2_ in _loc6_)
         {
            return _loc2_;
         }
         var _loc3_:OrderedObject = NpcManager.instance.getCurTaskTalk(this._npcClicked);
         _loc5_ = 0;
         _loc6_ = _loc3_;
         for(_loc4_ in _loc6_)
         {
            return _loc4_;
         }
         return null;
      }
      
      private function getTaskTalk() : XML
      {
         var _loc2_:String = null;
         var _loc3_:XML = null;
         var _loc5_:XML = null;
         var _loc1_:OrderedObject = NpcManager.instance.getCurStarterTalk(this._npcClicked);
         for(_loc2_ in _loc1_)
         {
         }
         var _loc6_:int = 0;
         var _loc7_:* = _loc1_;
         for each(_loc3_ in _loc7_)
         {
            return this.getXml(_loc3_);
         }
         var _loc4_:OrderedObject = NpcManager.instance.getCurTaskTalk(this._npcClicked);
         _loc6_ = 0;
         _loc7_ = _loc4_;
         for each(_loc5_ in _loc7_)
         {
            return this.getXml(_loc5_);
         }
         return null;
      }
      
      private function getXml(param1:XML) : XML
      {
         var _loc2_:XMLList = param1.dialog.context;
         if(_loc2_.length() > 1)
         {
            throw new Error("配置错了，不等于1！" + _loc2_.length());
         }
         var _loc3_:int = 0;
         var _loc4_:* = _loc2_;
         for each(param1 in _loc4_)
         {
            return param1;
         }
         return null;
      }
      
      private function dipatchTalkEvent(param1:int) : void
      {
         var _loc3_:TalkInfoBase = null;
         var _loc4_:String = null;
         if(!this._isNeedDispatched)
         {
            return;
         }
         var _loc2_:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
         if(param1 == -1)
         {
            _loc3_ = this._talkContextInfo;
         }
         else
         {
            _loc3_ = this._talkContextInfo.choiceArr[param1];
         }
         if(_loc3_.action != null && _loc3_.action != "")
         {
            TaskEventDispatcher.instance.dispatchEvent(new TaskEvent(TaskEvent.ON_TASK_ACTION,{"action":_loc3_.action}));
         }
         if(_loc3_.actionX != null && _loc3_.actionX != "")
         {
            ClickEffectHelper.doAuto("btn" + _loc3_.actionX);
         }
         if(_loc3_.startId != -1)
         {
            _loc2_.startTask(_loc3_.startId);
         }
         if(_loc3_.taskKey != null)
         {
            _loc2_.finishTask(_loc3_.taskKey);
         }
         if(_loc3_.comicKey != null)
         {
            BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.ON_DIALOG_END));
            _loc4_ = ActionHandler.instance.getEndComicTaskKey(_loc3_.comicKey);
            if(_loc4_ != null && _loc4_ != "")
            {
               BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.BEFORE_DIALOG_START,{"taskKey":TaskBarrageConfig.EndComicPrefix + _loc4_}));
            }
            ActionHandler.instance.doAction(ActionHandler.Comic,_loc3_.comicKey);
         }
         if(_loc3_.movieKey != null)
         {
            ModalDialogManager.getInstance().clearAll();
            ActionHandler.instance.doAction(ActionHandler.Movie,_loc3_.movieKey);
         }
         if(_loc3_.talkKey != null)
         {
            ActionHandler.instance.doAction(ActionHandler.Talk,_loc3_.talkKey);
         }
         if(_loc3_.taskTipsKey != null)
         {
            ActionHandler.instance.doAction(ActionHandler.TaskTips,_loc3_.taskTipsKey);
         }
         if(_loc3_.loadSceneKey != null)
         {
            ActionHandler.instance.doAction(ActionHandler.LoadScene,_loc3_.loadSceneKey);
         }
      }
      
      private function checkIsLastStep(param1:String) : Boolean
      {
         var _loc2_:ITaskService = ServiceContainer.getService(ITaskService);
         var _loc3_:TaskDefine = _loc2_.getTaskDefine(param1);
         if(_loc3_ == null)
         {
            return false;
         }
         return _loc3_.isEndStep == 1;
      }
      
      private function getTaskTalkCount() : int
      {
         var _loc3_:XML = null;
         var _loc4_:OrderedObject = null;
         var _loc5_:XML = null;
         var _loc1_:int = 0;
         var _loc2_:OrderedObject = NpcManager.instance.getCurStarterTalk(this._npcClicked);
         for each(_loc3_ in _loc2_)
         {
            _loc1_++;
         }
         _loc4_ = NpcManager.instance.getCurTaskTalk(this._npcClicked);
         for each(_loc5_ in _loc4_)
         {
            _loc1_++;
         }
         return _loc1_;
      }
      
      private function handleChoicePosition(param1:Sprite) : void
      {
         var orgy:Number = NaN;
         var sp:Sprite = param1;
         if(this.choiceArr.length == this._choiceCount)
         {
            orgy = this.textContext.textHeight + this.textContext.y + 10;
            ChoicePlaceHandler.setChoicePlace(this._choiceContainer,this.choiceArr);
            if(this.scrollPanel == null)
            {
               this.scrollPanel = new ScrollPane();
               this.container.addChild(this.scrollPanel);
            }
            this.scrollPanel.mouseEnabled = false;
            this.scrollPanel.mouseChildren = true;
            this._choiceContainer.mouseEnabled = false;
            this._choiceContainer.mouseChildren = true;
            this.scrollPanel.width = 563.2;
            this.scrollPanel.height = 118 - this.textContext.textHeight - 10;
            this.scrollPanel.x = orgX;
            this.scrollPanel.y = orgy;
            this.scrollPanel.horizontalScrollPolicy = ScrollPolicy.OFF;
            this.scrollPanel.source = this._choiceContainer;
            PanelMovieHelper.setChoiceInMovie(this.scrollPanel,function():void
            {
               _canClickBlankIfOnlyOneChoice = true;
            });
         }
      }
      
      private function onClickOk(param1:MouseEvent) : void
      {
         this.removeContainer();
      }
      
      private function removeContainer() : void
      {
         PanelMovieHelper.setIconOutMovie(this.container,function():void
         {
            removeDialog();
         });
      }
      
      public function dispose() : void
      {
         isShown = false;
         this.btnOk.removeEventListener(MouseEvent.CLICK,this.onClickOk);
         this.btnSkip.removeEventListener(MouseEvent.CLICK,this.onClickSkip);
         this.spBg.removeEventListener(MouseEvent.CLICK,this.onClickBg);
         this._sp = null;
         this._talkContextInfo = null;
         TweenLite.killTweensOf(this.container);
         this.container = null;
         this._canClickBlankIfOnlyOneChoice = true;
         this.btnOk = null;
         instance = null;
         this.npcService.dispatchEvent(new NpcServiceEvent(NpcServiceEvent.ON_END_NPC_TALK,{"npcId":this._npcClicked}));
         BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.ON_DIALOG_END));
      }
   }
}

