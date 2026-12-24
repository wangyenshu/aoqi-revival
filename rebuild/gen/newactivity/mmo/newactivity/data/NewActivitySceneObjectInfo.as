// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.data
{
   import com.adobe.utils.StringUtil;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.GlobalVariable;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.newactivity.INewActivitySceneObjectLoadedHandler;
   import mmo.interfaces.newactivity.NewActivitySceneObjectLoadedHandlerBase;
   import mmo.interfaces.survey.ISurvey;
   import mmo.loader.LoaderContainer;
   import mmo.newactivity.arrow.NewActivityArrowInfo;
   import mmo.newactivity.arrow.NewActivityGuideArrow;
   import mmo.newactivity.control.NewActivityControl;
   import mmo.newactivity.uitl.NewActivityUtil;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class NewActivitySceneObjectInfo
   {
      
      private static const HUDDistance:int = 150;
      
      private static const Delta:int = 20;
      
      private static const Top:int = 0;
      
      private static const Right:int = 1;
      
      private static const Bottom:int = 2;
      
      private static const Left:int = 3;
      
      private static const ArrowInfoConfig:Object = {
         "0":{"rotation":0},
         "1":{"rotation":90},
         "2":{"rotation":180},
         "3":{"rotation":270}
      };
      
      private var _name:String;
      
      private var _file:String;
      
      private var _cls:String;
      
      private var _sceneName:String;
      
      private var _layer:String;
      
      private var _point:Point;
      
      private var _tips:String;
      
      private var _handle:String;
      
      private var _params:String;
      
      private var _extParams:String;
      
      private var _mouseChildren:Boolean;
      
      private var _stopImmediatePropagation:Boolean;
      
      private var _rotation:Number;
      
      private var _arrowPoint:Point;
      
      private var _surveyId:int;
      
      private var _sceneObjectRes:InteractiveObject;
      
      private var _handlerFile:String;
      
      private var _handlerCls:String;
      
      private var _loadReshandler:INewActivitySceneObjectLoadedHandler;
      
      private var _loadReshandlerGlobal:INewActivitySceneObjectLoadedHandler;
      
      private var _isExternalCall:Boolean;
      
      private var _enabled:Boolean;
      
      private var _index:int;
      
      private var _startTime:String;
      
      public function NewActivitySceneObjectInfo(param1:XML, param2:String)
      {
         var _loc6_:String = null;
         var _loc7_:Array = null;
         super();
         this._name = param1.@name;
         this._file = param1.@file;
         this._cls = param1.@cls;
         var _loc3_:String = param1.@point;
         var _loc4_:int = parseInt(_loc3_.split(",")[0]);
         var _loc5_:int = parseInt(_loc3_.split(",")[1]);
         this._point = new Point(_loc4_,_loc5_);
         this._tips = param1.@tips;
         this._layer = param1.@layer;
         this._handle = param1.@handle;
         this._params = param1.@params;
         this._extParams = param1.@extParams;
         this._mouseChildren = param1.@mouseChildren == "true" ? true : false;
         this._stopImmediatePropagation = param1.@stopImmediatePropagation == "true" ? true : false;
         this._sceneName = param2;
         this._rotation = param1.@rotation;
         if(param1.@arrowpoint != undefined)
         {
            _loc6_ = param1.@arrowpoint;
            _loc7_ = _loc6_.split(",");
            this._arrowPoint = new Point(_loc7_[0],_loc7_[1]);
         }
         else
         {
            this._arrowPoint = null;
         }
         this._surveyId = -1;
         if(param1.@surveyId != undefined)
         {
            this._surveyId = param1.@surveyId;
         }
         this._handlerFile = param1.@loadedhandlerfile;
         this._handlerCls = param1.@loadedhandlercls;
         this._isExternalCall = false;
         if(param1.@isExternalCall != undefined)
         {
            this._isExternalCall = param1.@isExternalCall;
         }
         this._enabled = !this._isExternalCall;
         if(param1.@startTime != undefined)
         {
            this._startTime = param1.@startTime;
         }
      }
      
      public function get startTime() : String
      {
         return this._startTime;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get sceneName() : String
      {
         return this._sceneName;
      }
      
      public function get arrowPoint() : Point
      {
         return this._arrowPoint;
      }
      
      public function get rotation() : Number
      {
         return this._rotation;
      }
      
      public function get enabled() : Boolean
      {
         return this._enabled;
      }
      
      public function set enabled(param1:Boolean) : void
      {
         if(this._isExternalCall)
         {
            if(!(this._enabled = param1))
            {
               this._loadReshandlerGlobal = null;
            }
         }
      }
      
      public function isExternalCall() : Boolean
      {
         return this._isExternalCall;
      }
      
      public function loadAndAddSceneObject(param1:ApplicationDomain, param2:INewActivitySceneObjectLoadedHandler = null) : Boolean
      {
         if(param2 != null)
         {
            this._loadReshandlerGlobal = param2;
         }
         if(!this.checkCanAddScene())
         {
            return false;
         }
         this._loadReshandler = this._loadReshandlerGlobal;
         this._index = 0;
         NewActivityUtil.downloadResWithOutLock(this._file,this._cls,param1,this.onGetRes);
         if(this._handlerFile == null || this._handlerFile.length == 0 || this._handlerCls == null || this._handlerCls.length == 0)
         {
            this.handleAsync();
         }
         else
         {
            NewActivityUtil.downloadResWithOutLock(this._handlerFile,this._handlerCls,param1,this.onGetHandler);
         }
         return true;
      }
      
      public function addArrow() : void
      {
         this.onAddArrow(this._sceneObjectRes,this);
      }
      
      private function handleAsync() : void
      {
         ++this._index;
         if(this._index == 2)
         {
            this.checkAnddAddSceneObject(this._sceneObjectRes);
            this.onAddArrow(this._sceneObjectRes,this);
         }
      }
      
      private function onGetHandler(param1:NewActivitySceneObjectLoadedHandlerBase) : void
      {
         this._loadReshandler = param1;
         this.handleAsync();
      }
      
      private function onGetRes(param1:InteractiveObject) : void
      {
         this._sceneObjectRes = param1;
         if(this._sceneObjectRes is Sprite)
         {
            Sprite(this._sceneObjectRes).buttonMode = true;
            Sprite(this._sceneObjectRes).mouseEnabled = true;
            Sprite(this._sceneObjectRes).mouseChildren = this._mouseChildren;
         }
         this.handleAsync();
      }
      
      private function checkAnddAddSceneObject(param1:InteractiveObject) : void
      {
         var _loc2_:Sprite = null;
         if(this.checkCanAddScene())
         {
            _loc2_ = SceneManager.getInstance().loadedSceneInfo.scene[this._layer];
            param1.x = this._point.x;
            param1.y = this._point.y;
            param1.name = this._name;
            if(!StringUtil.isNullOrEmpty(this._tips))
            {
               TipsManager.getInstance().addTips(param1,this._tips);
            }
            _loc2_.addChild(param1);
            param1.addEventListener(MouseEvent.CLICK,this.onClickSceneObject);
            if(this._loadReshandler != null)
            {
               this._loadReshandler.onGetRes(param1);
            }
            SceneManager.getInstance().dispatchEvent(new SceneManagerEvent(SceneManagerEvent.SCENE_OBJECT_ADD_COMPLETE,param1));
         }
      }
      
      private function onClickSceneObject(param1:MouseEvent) : void
      {
         var _loc2_:ISurvey = null;
         if(this._stopImmediatePropagation)
         {
            param1.stopImmediatePropagation();
         }
         if(this._surveyId != -1)
         {
            _loc2_ = ServiceContainer.getService(ISurvey) as ISurvey;
            _loc2_.sendStatisticsInTwoMin(this._surveyId);
         }
         switch(this._handle)
         {
            case "btnService":
               InteractUtil.getService("getService_" + this._params + "_" + this._extParams);
               break;
            case NewActivityType.TryGetService:
               InteractUtil.getService("getService_" + this._params);
               break;
            case NewActivityType.CommonEvent:
               InteractUtil.dispatchCommonEvent(this._params);
               break;
            case NewActivityType.ChargeActivity:
               InteractUtil.getService("getService_ChargeActivity_showMainPanelByName_" + this._params);
               break;
            case NewActivityType.NewActivity:
               GlobalVariable.instance.setVar("will_click_and_open_new_act",true);
               NewActivityType.initNewAcivity(this._params,this._extParams);
               break;
            case NewActivityType.LoadScene:
               InteractUtil.jumpScene(this._params);
               break;
            case NewActivityType.AddGuideArrow:
               InteractUtil.addGuideArrowByKey(this._params);
               break;
            case NewActivityType.ShowDialog:
               this.showCommonDialog(this._params.split(","));
               break;
            case NewActivityType.TryAsyncGetServices:
               this.tryAsyncGetServices(this._params);
               break;
            default:
               throw new Error("没有处理操作：" + this._handle);
         }
      }
      
      private function showCommonDialog(param1:Array) : void
      {
         var params:Array = param1;
         var url:String = params[0];
         var cls:String = params[1];
         LoadResUtil.downloadResHelper(url,cls,function(param1:MovieClip):*
         {
            InteractUtil.regArrowBtns(param1);
            InteractUtil.regCommonEventClick(param1);
            InteractUtil.regServiceClick(param1);
            new InteractDialogBase().showHelper(param1);
         });
      }
      
      private function tryAsyncGetServices(param1:String) : void
      {
         var funcImpls:Array;
         var i:int = 0;
         var c:* = undefined;
         var params:String = param1;
         var buildFuncT:Function = function(param1:Array, param2:Array):Function
         {
            var paramsT:Array = null;
            var matcher:Array = null;
            var strsT:Array = param1;
            var funcImplsT:Array = param2;
            paramsT = strsT.slice(2);
            var j:int = 0;
            while(j < paramsT.length)
            {
               matcher = (paramsT[j] as String).match(/\$CALL([0-9]+)/);
               if(matcher != null)
               {
                  paramsT[j] = funcImplsT[int(matcher[1])];
               }
               j++;
            }
            return function():*
            {
               forSvc(strsT[0],function(param1:*):*
               {
                  (param1[strsT[1]] as Function).apply(null,paramsT);
               });
            };
         };
         var funcs:Array = [];
         var stacks:Array = [[]];
         i = params.length - 1;
         while(i >= 0)
         {
            c = params.charAt(i);
            if(c == ")")
            {
               stacks.push([]);
            }
            else if(c == "(")
            {
               funcs.unshift(stacks.pop());
               stacks[stacks.length - 1].push(funcs.length - 1);
               stacks[stacks.length - 1].push("L");
               stacks[stacks.length - 1].push("L");
               stacks[stacks.length - 1].push("A");
               stacks[stacks.length - 1].push("C");
               stacks[stacks.length - 1].push("$");
            }
            else
            {
               stacks[stacks.length - 1].push(c);
            }
            i--;
         }
         funcImpls = new Array(funcs.length);
         i = 0;
         while(i < funcImpls.length)
         {
            funcImpls[i] = buildFuncT(funcs[i].reverse().join("").split("_"),funcImpls);
            i++;
         }
         buildFuncT(stacks[0].reverse().join("").split("_"),funcImpls).apply();
      }
      
      public function disposeSceneObject() : void
      {
         if(this._sceneObjectRes != null)
         {
            this._sceneObjectRes.removeEventListener(MouseEvent.CLICK,this.onClickSceneObject);
         }
         DisplayUtil.stopAndRemove(this._sceneObjectRes);
         this._sceneObjectRes = null;
         if(this._loadReshandler != null)
         {
            this._loadReshandler.disposeRes();
            this._loadReshandler = null;
         }
      }
      
      private function checkCanAddScene() : Boolean
      {
         return this._enabled && this._sceneName == NewActivityUtil.getCurrentSceneName();
      }
      
      private function onAddArrow(param1:InteractiveObject, param2:NewActivitySceneObjectInfo) : void
      {
         var _loc4_:Rectangle = null;
         if(!this.isCanAddArrow(param1,param2))
         {
            return;
         }
         var _loc3_:NewActivityArrowInfo = null;
         if(param2.arrowPoint != null)
         {
            _loc3_ = new NewActivityArrowInfo(param2.sceneName,param2.arrowPoint,param2.rotation);
         }
         else
         {
            _loc4_ = param1.getBounds(param1.parent);
            _loc3_ = this.determineArrowInfo(_loc4_,param2.sceneName,param1);
         }
         NewActivityGuideArrow.instance.checkAddArrow(_loc3_);
         NewActivityControl.instance.model.needArrowSceneObjectInfo = null;
      }
      
      private function isCanAddArrow(param1:InteractiveObject, param2:NewActivitySceneObjectInfo) : Boolean
      {
         if(NewActivityControl.instance.model.needArrowSceneObjectInfo == null)
         {
            return false;
         }
         if(NewActivityControl.instance.model.needArrowSceneObjectInfo.name != param2.name)
         {
            return false;
         }
         var _loc3_:String = NewActivityUtil.getCurrentSceneName();
         if(_loc3_ != param2.sceneName)
         {
            return false;
         }
         if(param1.parent == null)
         {
            return false;
         }
         return true;
      }
      
      private function determineArrowInfo(param1:Rectangle, param2:String, param3:InteractiveObject) : NewActivityArrowInfo
      {
         var _loc5_:Point = null;
         var _loc4_:Point = this.getRoundCenter(param1);
         if(param1.top > HUDDistance && param1.left > HUDDistance && param1.right < LoaderContainer.stageWidth - HUDDistance)
         {
            _loc5_ = new Point(param3.x,param1.top + Delta);
            return new NewActivityArrowInfo(param2,_loc5_,ArrowInfoConfig[Top]["rotation"]);
         }
         if(_loc4_.x < LoaderContainer.stageWidth / 2)
         {
            _loc5_ = new Point(param1.right - Delta,_loc4_.y);
            return new NewActivityArrowInfo(param2,_loc5_,ArrowInfoConfig[Right]["rotation"]);
         }
         if(_loc4_.x > LoaderContainer.stageWidth / 2)
         {
            _loc5_ = new Point(param1.left + Delta,_loc4_.y);
            return new NewActivityArrowInfo(param2,_loc5_,ArrowInfoConfig[Left]["rotation"]);
         }
         if(_loc4_.y < LoaderContainer.stageWidth / 2)
         {
            _loc5_ = new Point(param3.x,param1.bottom - Delta);
            return new NewActivityArrowInfo(param2,_loc5_,ArrowInfoConfig[Bottom]["rotation"]);
         }
         _loc5_ = new Point(param3.x,param1.top + Delta);
         return new NewActivityArrowInfo(param2,_loc5_,ArrowInfoConfig[Top]["rotation"]);
      }
      
      private function getRoundCenter(param1:Rectangle) : Point
      {
         return new Point((param1.left + param1.right) / 2,(param1.top + param1.bottom) / 2);
      }
   }
}

