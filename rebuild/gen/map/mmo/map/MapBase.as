// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import mmo.common.AlignType;
   import mmo.common.DisplayUtil;
   import mmo.common.JsProxy;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.helper.ActUtil;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IDispose;
   import mmo.map.componet.AreaModuleSp;
   import mmo.map.componet.CommonMapSp;
   import mmo.map.componet.SearchGroupSp;
   import mmo.map.config.MapServiceConfig;
   
   public class MapBase extends Sprite implements IDispose
   {
      
      private var _btnAddFav:SimpleButton;
      
      private var _btnClose:SimpleButton;
      
      private var _mapSprite:Sprite;
      
      private var _mcShowSceneName:MovieClip;
      
      private var _txtZone:TextField;
      
      private var mapScene:String;
      
      private var _spPage:Sprite;
      
      private var _mcBg:MovieClip;
      
      private var _mapFrame:int;
      
      private var _areaModuleSp:AreaModuleSp;
      
      private var _commonMapSp:CommonMapSp;
      
      private var _searchGroupSp:SearchGroupSp;
      
      public function MapBase(param1:Sprite)
      {
         super();
         this._mapSprite = param1;
      }
      
      public function close() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      public function dispose() : void
      {
         DisplayUtil.stopAndRemove(this);
         this.removeListener();
         if(this._commonMapSp)
         {
            this._commonMapSp.onRemoveFromStage();
         }
         if(this._areaModuleSp)
         {
            this._areaModuleSp.onRemoveFromStage();
         }
         if(this._searchGroupSp)
         {
            this._searchGroupSp.onRemoveFromStage();
         }
      }
      
      public function get isShown() : Boolean
      {
         return this._mapSprite.stage != null;
      }
      
      public function show() : void
      {
         this.addCommonIconsSp();
         this.addSearchGroupSp();
         this.initComponent();
         this.addAreaModuleSp();
         this.addChild(this._mapSprite);
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this,AlignType.NONE,PanelEffect.NONE,true,0,0);
         this.initListener();
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("onMapShowEvent",{"mapRes":this}));
         this.setMapFrame();
      }
      
      private function addCommonIconsSp() : void
      {
         var _loc1_:Sprite = this._mapSprite["commonIconContainer"];
         if(this._commonMapSp == null)
         {
            this._commonMapSp = new CommonMapSp();
            _loc1_.addChild(this._commonMapSp);
         }
         else
         {
            this._commonMapSp.onAdd2Stage();
         }
      }
      
      private function addSearchGroupSp() : void
      {
         var _loc1_:Sprite = this._mapSprite["searchGroupContainer"];
         DisplayUtil.clearContainer(_loc1_);
         this._searchGroupSp = new SearchGroupSp();
         _loc1_.addChild(this._searchGroupSp);
         this._searchGroupSp.onAdd2Stage();
      }
      
      private function addAreaModuleSp() : void
      {
         var _loc1_:Sprite = this._mapSprite["areaModuleContainer"];
         if(this._areaModuleSp == null)
         {
            this._areaModuleSp = new AreaModuleSp();
            _loc1_.addChild(this._areaModuleSp);
         }
         else
         {
            this._areaModuleSp.onAdd2Stage();
         }
      }
      
      private function initComponent() : void
      {
         this._txtZone = this._mapSprite.getChildByName("zone") as TextField;
         this._txtZone.text = UserInfo.zoneWholeName;
         this._btnAddFav = this._mapSprite.getChildByName("addfav") as SimpleButton;
         this._btnClose = this._mapSprite.getChildByName("close") as SimpleButton;
         this._mcShowSceneName = this._mapSprite.getChildByName("btnShowSceneName") as MovieClip;
         this._spPage = this._mapSprite.getChildByName("spPage") as Sprite;
         this._mcBg = this._mapSprite.getChildByName("mcBg") as MovieClip;
         this._mapFrame = 1;
         if(MapServiceConfig.isMultiMapOnline())
         {
            this._spPage.visible = true;
         }
         else
         {
            this._spPage.visible = false;
         }
         if(MapServiceConfig.isShowAreaName)
         {
            this._mcShowSceneName.gotoAndStop(2);
         }
         else
         {
            this._mcShowSceneName.gotoAndStop(1);
         }
      }
      
      private function initListener() : void
      {
         this._btnAddFav.addEventListener(MouseEvent.CLICK,this.onAddFavClick);
         this._btnClose.addEventListener(MouseEvent.CLICK,this.onCloseClick);
         this._mcShowSceneName.addEventListener(MouseEvent.CLICK,this.onShowSceneName);
         SimpleButton(this._spPage["btnL"]).addEventListener(MouseEvent.CLICK,this.onClickLeftMap);
         SimpleButton(this._spPage["btnR"]).addEventListener(MouseEvent.CLICK,this.onClickRightMap);
      }
      
      private function setMapFrame() : void
      {
         this._mcBg.gotoAndStop(this._mapFrame);
         this._areaModuleSp.setAreaFrame(this._mapFrame);
         SimpleButton(this._spPage["btnL"]).visible = this._mapFrame > 1;
         SimpleButton(this._spPage["btnR"]).visible = this._mapFrame < this._mcBg.totalFrames;
      }
      
      private function onClickLeftMap(param1:MouseEvent) : void
      {
         if(this._mapFrame <= 1)
         {
            return;
         }
         --this._mapFrame;
         this.setMapFrame();
      }
      
      private function onClickRightMap(param1:MouseEvent) : void
      {
         if(this._mapFrame >= this._mcBg.totalFrames)
         {
            return;
         }
         ++this._mapFrame;
         this.setMapFrame();
      }
      
      private function showTweenEffect(param1:Number) : void
      {
         var effectDis:Number = param1;
         this._areaModuleSp.visible = false;
         ActUtil.lockScreen(true);
         TweenLite.to(this._mcBg,0.15,{
            "x":effectDis,
            "ease":Linear.easeNone,
            "onComplete":function():*
            {
               setMapFrame();
               _mcBg.x = 0 - effectDis;
               TweenLite.to(_mcBg,0.15,{
                  "x":0,
                  "ease":Linear.easeNone,
                  "onComplete":finishTweenEffect
               });
            }
         });
      }
      
      private function finishTweenEffect() : void
      {
         this._areaModuleSp.visible = true;
         ActUtil.lockScreen(false);
      }
      
      private function onAddFavClick(param1:MouseEvent) : void
      {
         JsProxy.addFavorite("map");
      }
      
      private function onCloseClick(param1:MouseEvent) : void
      {
         this.close();
      }
      
      private function onShowSceneName(param1:MouseEvent) : void
      {
         MapServiceConfig.isShowAreaName = !MapServiceConfig.isShowAreaName;
         if(MapServiceConfig.isShowAreaName)
         {
            this._mcShowSceneName.gotoAndStop(2);
         }
         else
         {
            this._mcShowSceneName.gotoAndStop(1);
         }
         this._areaModuleSp.refreshSceneNameSp();
      }
      
      private function removeListener() : void
      {
         this._btnAddFav.removeEventListener(MouseEvent.CLICK,this.onAddFavClick);
         this._btnClose.removeEventListener(MouseEvent.CLICK,this.onCloseClick);
         this._mcShowSceneName.removeEventListener(MouseEvent.CLICK,this.onShowSceneName);
      }
   }
}

