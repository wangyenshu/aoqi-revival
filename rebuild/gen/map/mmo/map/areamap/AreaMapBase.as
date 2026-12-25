// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the live world map has places of later years; the 2014 configuration does not know them, so they are hidden (the live map threw), and so are their names (mmo.revival.MapPlaces2014.hideNamesOf: the area's picture holds them apart from the places).
package mmo.map.areamap
{
   import com.greensock.TweenLite;
   import mmo.revival.MapPlaces2014;
   import com.greensock.easing.Linear;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;
   import mmo.loader.LoaderContainer;
   import mmo.map.componet.WeeklySceneIcon;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.panel.MapServiceUtil;
   import mmo.play.scene.SceneManager;
   
   public class AreaMapBase extends Sprite
   {
      
      private static const SCENE_ICON_CLS:String = "mmo.map.AreaSceneIcon_Res";
      
      private var _arrArea:Array;
      
      private var _areaMaps:MovieClip;
      
      private var _btnBack:SimpleButton;
      
      private var _areaMapSprite:Sprite;
      
      private var _backPt:Point;
      
      private var _starPt:Point;
      
      private var _tx:MovieClip;
      
      private var _onBackCallback:Function;
      
      private var _arrayNeedAddSceneData:Array;
      
      private var _arrayAddSceneIcons:Array;
      
      private var _areaTargetPoint:Point;
      
      public function AreaMapBase(param1:Sprite, param2:Boolean, param3:Point, param4:Function = null, param5:Array = null, param6:Point = null)
      {
         super();
         this._areaMapSprite = param1;
         this._backPt = param3;
         this._onBackCallback = param4;
         this._arrayNeedAddSceneData = param5;
         if(this._arrayNeedAddSceneData == null)
         {
            this._arrayNeedAddSceneData = [];
         }
         this._areaTargetPoint = param6;
         this.addChild(this._areaMapSprite);
      }
      
      public function initAreaMapBase() : void
      {
         this.initComponent();
         this.initListener();
      }
      
      private function onBack() : void
      {
         this._areaMapSprite.scaleX = 1;
         this._areaMapSprite.scaleY = 1;
         DisplayUtil.stopAndRemove(this._tx);
         if(this._onBackCallback != null)
         {
            this._onBackCallback.apply();
         }
      }
      
      protected function initComponent() : void
      {
         this._tx = MapServiceUtil.getInstance(MapServiceConfig.TOU_XIANG) as MovieClip;
         this._btnBack = this._areaMapSprite.getChildByName("btnBack") as SimpleButton;
         this._areaMaps = this._areaMapSprite.getChildByName("areas") as MovieClip;
         this._arrArea = [];
         this.loadAddSceneIcons();
         this.setSceneName();
         this.initAreas();
         this.showTouXiang();
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("KEI_Event_onAreaShow",{"placeIcons":this._arrArea}));
      }
      
      private function initAreas() : void
      {
         var _loc2_:Sprite = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._areaMaps.numChildren)
         {
            _loc2_ = this._areaMaps.getChildAt(_loc1_) as Sprite;
            if(null != _loc2_)
            {
               if(_loc2_ != null && _loc2_.name.indexOf(MapServiceConfig.BUTTON_NAME_PREFIX) != -1)
               {
                  this._arrArea.push(_loc2_);
               }
            }
            _loc1_++;
         }
      }
      
      private function loadAddSceneIcons() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Point = null;
         var _loc3_:MovieClip = null;
         var _loc4_:WeeklySceneIcon = null;
         this._arrayAddSceneIcons = [];
         var _loc5_:int = 0;
         while(_loc5_ < this._arrayNeedAddSceneData.length)
         {
            _loc1_ = this._arrayNeedAddSceneData[_loc5_];
            _loc3_ = MapServiceUtil.getInstance(SCENE_ICON_CLS);
            _loc2_ = this.parsePointByStr(_loc1_["point"]);
            _loc2_.x = _loc2_.x - this._areaTargetPoint.x + 12;
            _loc2_.y = _loc2_.y - this._areaTargetPoint.y + 6;
            _loc4_ = new WeeklySceneIcon(_loc3_,_loc1_["name"],_loc1_["desc"],_loc2_);
            this._arrayAddSceneIcons.push(_loc4_);
            this._areaMapSprite.addChild(_loc3_);
            _loc5_++;
         }
      }
      
      private function parsePointByStr(param1:String) : Point
      {
         var _loc2_:Array = param1.split(",");
         if(_loc2_.length < 2)
         {
            return new Point();
         }
         return new Point(_loc2_[0],_loc2_[1]);
      }
      
      public function setSceneName() : void
      {
         if(MapServiceConfig.isShowAreaName)
         {
            this._areaMaps.gotoAndStop(2);
         }
         else
         {
            this._areaMaps.gotoAndStop(1);
         }
         this.refreshSceneIconName(MapServiceConfig.isShowAreaName);
         if(this._arrArea != null)
         {
            MapPlaces2014.hideNamesOf(this._arrArea,this._areaMaps,this._areaMaps);
         }
      }
      
      private function refreshSceneIconName(param1:Boolean) : void
      {
         var _loc2_:WeeklySceneIcon = null;
         var _loc3_:int = 0;
         while(_loc3_ < this._arrayAddSceneIcons.length)
         {
            _loc2_ = this._arrayAddSceneIcons[_loc3_];
            _loc2_.setShowSceneNameState(param1);
            _loc3_++;
         }
      }
      
      private function showTouXiang() : void
      {
         var _loc1_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         _loc1_.toLocaleLowerCase();
         var _loc2_:String = ConfigReader.instance.getMapScene(_loc1_);
         var _loc3_:Sprite = this.getTargetSceneSp(_loc2_);
         if(_loc3_ == null)
         {
            _loc3_ = this.getTargetSceneSpOnAddIcon(_loc2_);
         }
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.addChild(this._tx);
         this._tx.mouseChildren = false;
         this._tx.mouseEnabled = false;
      }
      
      private function getTargetSceneSp(param1:String) : Sprite
      {
         var _loc3_:Sprite = null;
         var _loc4_:String = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._areaMaps.numChildren)
         {
            _loc3_ = this._areaMaps.getChildAt(_loc2_) as Sprite;
            if(null != _loc3_)
            {
               _loc4_ = _loc3_.name.split("_")[1];
               if(_loc4_ == param1)
               {
                  return _loc3_;
               }
            }
            _loc2_++;
         }
         return null;
      }
      
      private function getTargetSceneSpOnAddIcon(param1:String) : Sprite
      {
         var _loc2_:WeeklySceneIcon = null;
         var _loc3_:int = 0;
         while(_loc3_ < this._arrayAddSceneIcons.length)
         {
            _loc2_ = this._arrayAddSceneIcons[_loc3_];
            if(_loc2_.sceneName == param1)
            {
               return _loc2_.view;
            }
            _loc3_++;
         }
         return null;
      }
      
      protected function initListener() : void
      {
         this.initAreaListener();
         this._btnBack.addEventListener(MouseEvent.CLICK,this.onBackClick);
      }
      
      private function initAreaListener() : void
      {
         var _loc1_:Sprite = null;
         for each(_loc1_ in this._arrArea)
         {
            _loc1_.addEventListener(MouseEvent.CLICK,this.onButtonClick);
            this.addTips(_loc1_);
         }
         MapPlaces2014.hideNamesOf(this._arrArea,this._areaMaps,this._areaMaps);
      }
      
      private function addTips(param1:InteractiveObject) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         TipsManager.getInstance().removeTips(param1);
         if(param1.name == "scene_dreamisland1")
         {
            TipsManager.getInstance().addTips(param1,"危机中的梦之岛");
         }
         else if(param1.name == "scene_duel")
         {
            TipsManager.getInstance().addTips(param1,"决斗场");
         }
         else
         {
            _loc2_ = param1.name.split("_")[1];
            _loc3_ = ConfigReader.instance.getSceneDescription(_loc2_);
            if(_loc3_ != null)
            {
               TipsManager.getInstance().addTips(param1,_loc3_);
            }
            else
            {
               param1.visible = false;
            }
         }
      }
      
      private function onButtonClick(param1:MouseEvent) : void
      {
         var _loc2_:String = param1.currentTarget.name;
         var _loc3_:String = _loc2_.split("_")[1];
         MapServiceUtil.jumpScene(_loc3_);
      }
      
      private function onBackClick(param1:MouseEvent) : void
      {
         var tw:TweenLite = null;
         var evt:MouseEvent = param1;
         var frameRate:int = Math.floor(LoaderContainer.instance.stage.frameRate * 0.15);
         frameRate = frameRate <= 0 ? 1 : frameRate;
         tw = TweenLite.to(this,frameRate,{
            "useFrames":true,
            "x":this._backPt.x,
            "y":this._backPt.y,
            "scaleX":0.3,
            "scaleY":0.2,
            "ease":Linear.easeIn,
            "onComplete":function():void
            {
               tw.kill();
               onBack();
            }
         });
      }
      
      public function dispose() : void
      {
         DisplayUtil.stopAndRemove(this._tx);
         this.removeListener();
      }
      
      private function removeListener() : void
      {
         var _loc1_:Sprite = null;
         for each(_loc1_ in this._arrArea)
         {
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onButtonClick);
         }
         this._btnBack.removeEventListener(MouseEvent.CLICK,this.onBackClick);
      }
   }
}

