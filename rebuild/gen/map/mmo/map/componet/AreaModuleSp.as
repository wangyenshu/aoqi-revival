// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): a type the decompiler lost (the icons are SimpleButtons); the areas of later years (no place of them is in the 2014 configuration or of 2015: tools/gen_maptips2015.py leaves them out of the tips) are hidden with their names (mmo.revival.MapPlaces2014.hideNamesOf).
package mmo.map.componet
{
   import com.greensock.TweenLite;
   import mmo.revival.MapPlaces2014;
   import com.greensock.easing.Linear;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import mmo.common.DisplayUtil;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;
   import mmo.loader.LoaderContainer;
   import mmo.map.areamap.AreaMapBase;
   import mmo.map.areamap.ScenesInArea;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.panel.BuildTipsPanelHelper;
   import mmo.map.panel.MapServiceUtil;
   import mmo.map.tips.TipsResourceReader;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.scene.SceneManager;
   
   public class AreaModuleSp extends Sprite
   {
      
      private var _tx:MovieClip;
      
      private var _res:Sprite;
      
      private var _icons:Vector.<SimpleButton> = new Vector.<SimpleButton>();
      
      private var _txContaners:Vector.<Sprite> = new Vector.<Sprite>();
      
      private var _areaNameSp:MovieClip;
      
      private var _clickAreaButton:InteractiveObject;
      
      private var _addLayer:Sprite;
      
      private var _areaMapBase:AreaMapBase;
      
      private var _hotIconGroupSp:HotIconGroupSp;
      
      private const AreaTargetPoint:Point = new Point(480,280);
      
      public function AreaModuleSp()
      {
         super();
         this._res = MapServiceUtil.getInstance(MapServiceConfig.AREA_MODULE_CLS);
         this.init();
         this.addChild(this._res);
      }
      
      public function onAdd2Stage() : void
      {
         var _loc1_:InteractiveObject = null;
         var _loc2_:String = null;
         var _loc3_:Sprite = null;
         for each(_loc1_ in this._icons)
         {
            _loc2_ = _loc1_.name;
            _loc3_ = BuildTipsPanelHelper.instance.buildTipsResource(_loc2_);
            TipsManager.getInstance().addCustomTips(_loc1_,_loc3_,null,0,20);
         }
         this._hotIconGroupSp.onAdd2Stage();
         this.showTouXiang();
      }
      
      public function onRemoveFromStage() : void
      {
         if(this._areaMapBase != null)
         {
            if(this._addLayer.contains(this._areaMapBase))
            {
               this.removeAreaMap();
            }
            this._areaMapBase.dispose();
            this._areaMapBase = null;
         }
         this._hotIconGroupSp.onRemoveFromStage();
         DisplayUtil.stopAndRemove(this._tx);
      }
      
      public function refreshSceneNameSp() : void
      {
         this._areaNameSp.visible = MapServiceConfig.isShowAreaName;
         if(this._areaMapBase != null)
         {
            this._areaMapBase.setSceneName();
         }
      }
      
      private function init() : void
      {
         this._tx = MapServiceUtil.getInstance(MapServiceConfig.TOU_XIANG) as MovieClip;
         this._tx.mouseEnabled = false;
         this._areaNameSp = this._res["areaNames"];
         this._addLayer = this._res["addLayer"];
         this._addLayer.visible = false;
         this.addHotIconsSp();
         this.setAreaFrame();
         this.showTouXiang();
      }
      
      public function setAreaFrame(param1:int = 1) : void
      {
         var _loc2_:MovieClip = this._res["areas"];
         _loc2_.gotoAndStop(param1);
         this._areaNameSp.gotoAndStop(param1);
         this.initAreas();
         this.initAreaListener();
         this._hotIconGroupSp.setShowHotIcon(param1);
         MapPlaces2014.hideNamesOf(this._icons,this._areaNameSp,this._res);
      }
      
      private function initAreas() : void
      {
         var _loc3_:InteractiveObject = null;
         var _loc1_:Sprite = this._res["areas"];
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.numChildren)
         {
            _loc3_ = _loc1_.getChildAt(_loc2_) as InteractiveObject;
            if(null != _loc3_)
            {
               if(_loc3_.name.indexOf(MapServiceConfig.AREA_TX__AFTERFIX) != -1)
               {
                  _loc3_.alpha = 0;
                  _loc3_.mouseEnabled = false;
                  MovieClip(_loc3_).mouseChildren = false;
                  this._txContaners.push(_loc3_);
               }
               else if(_loc3_.name.indexOf(MapServiceConfig.AREA_NAME_PREFIX) != -1)
               {
                  _loc3_.visible = TipsResourceReader.instance.getScenesInArea(_loc3_.name) != null;
                  if(this._icons.indexOf(_loc3_ as SimpleButton) < 0)
                  {
                     this._icons.push(_loc3_ as SimpleButton);
                  }
               }
            }
            _loc2_++;
         }
      }
      
      private function addHotIconsSp() : void
      {
         var _loc1_:Sprite = this._res["hotIconContainer"];
         if(this._hotIconGroupSp == null)
         {
            this._hotIconGroupSp = new HotIconGroupSp("area");
            _loc1_.addChild(this._hotIconGroupSp);
         }
      }
      
      private function initAreaListener() : void
      {
         var _loc1_:InteractiveObject = null;
         var _loc2_:String = null;
         var _loc3_:Sprite = null;
         for each(_loc1_ in this._icons)
         {
            _loc1_.addEventListener(MouseEvent.CLICK,this.onAreaClick);
            _loc2_ = _loc1_.name;
            _loc3_ = BuildTipsPanelHelper.instance.buildTipsResource(_loc2_);
            TipsManager.getInstance().addCustomTips(_loc1_,_loc3_,null,0,20);
         }
      }
      
      private function onButtonClick(param1:MouseEvent) : void
      {
         var _loc2_:String = (param1.currentTarget as InteractiveObject).name;
         var _loc3_:String = _loc2_.split("_")[1];
         if(_loc3_ == "cookservice")
         {
            InteractUtil.getService("btnGetService_CookService_showMainPanel");
         }
         else
         {
            InteractUtil.jumpScene(_loc3_);
         }
      }
      
      private function onAreaClick(param1:MouseEvent) : void
      {
         var _loc3_:Sprite = null;
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("onClickAreaEvent",{}));
         this._clickAreaButton = param1.target as InteractiveObject;
         var _loc2_:String = this._clickAreaButton.name.split("_")[1];
         if(MapServiceUtil.resDomain.hasDefinition(MapServiceConfig.AREA_CLS_PREFIX + _loc2_))
         {
            _loc3_ = MapServiceUtil.getInstance(MapServiceConfig.AREA_CLS_PREFIX + _loc2_);
            this.afterDownloadArea(_loc3_);
         }
         else
         {
            LoadResUtil.getResInDomian(MapServiceConfig.AREA_RES_URL + _loc2_,MapServiceConfig.AREA_CLS_PREFIX + _loc2_,this.onLoadComplete,MapServiceUtil.resDomain);
         }
      }
      
      private function onLoadComplete(param1:Sprite) : void
      {
         this.afterDownloadArea(param1);
      }
      
      private function afterDownloadArea(param1:Sprite) : void
      {
         var _loc7_:TextField = null;
         MapServiceUtil.addStatisticsByKey(this._clickAreaButton.name);
         var _loc2_:String = this._clickAreaButton.name;
         var _loc3_:String = _loc2_.split("_")[1];
         var _loc4_:Point = this._clickAreaButton.localToGlobal(new Point(0,0));
         var _loc5_:ScenesInArea = TipsResourceReader.instance.getScenesInArea(_loc2_);
         var _loc6_:Array = [];
         if(_loc5_ != null)
         {
            _loc6_ = _loc5_.arrayNeedAddSceneData;
         }
         this._areaMapBase = new AreaMapBase(param1,MapServiceConfig.isShowAreaName,_loc4_,this.removeAreaMap,_loc6_,new Point(this.AreaTargetPoint.x + this._addLayer.x,this.AreaTargetPoint.y + this._addLayer.y));
         if(ConfigReader.instance.debug)
         {
            _loc7_ = new TextField();
            _loc7_.x = -520;
            _loc7_.y = 120;
            _loc7_.defaultTextFormat = new TextFormat(null,14);
            _loc7_.text = "DEBUG: area_resource_" + _loc3_;
            _loc7_.width = 200;
            _loc7_.textColor = 16777215;
            _loc7_.filters = [new GlowFilter(0,1,2,2)];
            this._areaMapBase.addChild(_loc7_);
         }
         this._areaMapBase.initAreaMapBase();
         this._areaMapBase.x = _loc4_.x;
         this._areaMapBase.y = _loc4_.y;
         this._areaMapBase.scaleX = 0.4;
         this._areaMapBase.scaleY = 0.4;
         this._addLayer.visible = true;
         this._addLayer.addChild(this._areaMapBase);
         TweenLite.killTweensOf(this._areaMapBase);
         this.tweenArea();
      }
      
      private function tweenArea() : void
      {
         var tw:TweenLite = null;
         var frameRate:Number = Math.floor(LoaderContainer.instance.stage.frameRate * 0.15);
         frameRate = frameRate <= 0 ? 1 : frameRate;
         tw = TweenLite.to(this._areaMapBase,frameRate,{
            "overwrite":1,
            "useFrames":true,
            "x":this.AreaTargetPoint.x,
            "y":this.AreaTargetPoint.y,
            "scaleX":1,
            "scaleY":1,
            "ease":Linear.easeIn,
            "onComplete":function():void
            {
               tw.kill();
               tw = null;
            }
         });
      }
      
      private function removeAreaMap() : void
      {
         this._addLayer.removeChild(this._areaMapBase);
         this._addLayer.visible = false;
      }
      
      private function showTouXiang() : void
      {
         var _loc3_:Sprite = null;
         var _loc4_:Array = null;
         var _loc5_:String = null;
         var _loc6_:ScenesInArea = null;
         var _loc7_:int = 0;
         var _loc8_:Boolean = false;
         var _loc1_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         _loc1_.toLocaleLowerCase();
         var _loc2_:String = ConfigReader.instance.getMapScene(_loc1_);
         for each(_loc3_ in this._txContaners)
         {
            _loc4_ = _loc3_.name.split("_");
            _loc5_ = _loc4_[0] + "_" + _loc4_[1];
            _loc6_ = TipsResourceReader.instance.getScenesInArea(_loc5_);
            if(_loc6_ != null)
            {
               _loc7_ = _loc6_._sceneNames.indexOf(_loc2_);
               _loc8_ = _loc7_ == -1 ? false : true;
               if(_loc8_)
               {
                  _loc3_.addChild(this._tx);
                  _loc3_.alpha = 1;
                  _loc3_.alpha = 1;
                  _loc3_.visible = true;
                  break;
               }
            }
         }
      }
   }
}

