// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.panel
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.config.TipsSceneInfo;
   import mmo.map.config.TipsTittleInfo;
   import mmo.map.config.TipsTxtUnitInfo;
   import mmo.map.tips.TipsResourceReader;
   import mmo.region.Translator;
   
   public class BuildTipsPanelHelper
   {
      
      private static var _instance:BuildTipsPanelHelper;
      
      private static var TOP_BG_HEIGHT_GAP:int;
      
      private static const TOP_BAR_FONT_SIZE:int = 14;
      
      private static const TOP_BAR_FONT_COLOR:String = "0x663300";
      
      private static const TOP_BAR_FONT:String = "方正粗圆简体";
      
      private static const TEXT_DEFAULT_COLOR:String = "0x5c5eb4";
      
      private static const TEXT_DEFAULT_FONT:String = "宋体";
      
      private static const TEXT_DEFAULT_SIZE:int = 12;
      
      private static const TEXT_MAX_WIDTH:int = 160;
      
      private static const TITTLE_START_Y_FROM_CC:int = 1;
      
      private static const TITTLE_TXT_START_X_FROM_CC:int = 30;
      
      private static const TITTLE_ICON_START_X_FROM_CC:int = 5;
      
      private static const TITTLE_LINE_START_X_FROM_CC:int = 30;
      
      private static const LINE_HEIGHT:int = 14;
      
      private static const LINE_GAP:int = 1;
      
      private static const AREA_TXT_START_X_FROM_CC:int = 60;
      
      private static const AREA_ICON_START_X_FROM_CC:int = 30;
      
      private static const TEXT_AREA_SIZE:int = 14;
      
      private static const AREA_LINE_HEIGHT:int = 16;
      
      private static const AREA_LINE_GAP:int = 7;
      
      private static const AREA_START_Y_FROM_CC:int = 15;
      
      private static var TOP_BAR_POINT:Point = new Point();
      
      private static var CC_POINT:Point = new Point();
      
      private static const TXT_MAX_WIDTHS:Array = [98,175,175];
      
      private var heigthUnitNum:Number = 0;
      
      private var _tipsMap:HashMap = new HashMap(true);
      
      public function BuildTipsPanelHelper()
      {
         super();
      }
      
      public static function get instance() : BuildTipsPanelHelper
      {
         if(_instance == null)
         {
            _instance = new BuildTipsPanelHelper();
         }
         return _instance;
      }
      
      public function buildTipsResource(param1:String) : Sprite
      {
         var _loc2_:TipsSceneInfo = null;
         var _loc3_:Sprite = null;
         var _loc4_:Boolean = false;
         var _loc5_:Number = NaN;
         if(this._tipsMap.getValue(param1) != null)
         {
            return this._tipsMap.getValue(param1);
         }
         _loc2_ = TipsResourceReader.instance.getTipResourceInfo(param1);
         _loc3_ = MapServiceUtil.getInstance("mmo.map.tips.CommonRes");
         if(_loc2_ != null)
         {
            _loc4_ = param1.indexOf(MapServiceConfig.AREA_NAME_PREFIX) != -1;
            _loc5_ = this.caculateCCHeight(_loc2_,_loc4_);
            this.ajustContentHeight(_loc3_,_loc5_);
            this.setTopBar(_loc3_,_loc2_);
            this.setTittles(_loc3_,_loc2_,_loc4_);
            this._tipsMap.add(param1,_loc3_);
         }
         return _loc3_;
      }
      
      private function setTopBar(param1:Sprite, param2:TipsSceneInfo) : void
      {
         var _loc3_:Sprite = param1["topBar"];
         var _loc4_:String = param2.desc;
         var _loc5_:TextFormat = this.buildTextFormat(TOP_BAR_FONT_COLOR,TOP_BAR_FONT_SIZE,true);
         var _loc6_:TextField = this.buildAndSetText(_loc4_,_loc5_,TXT_MAX_WIDTHS[0]);
         param1.addChild(_loc6_);
         _loc6_.x = _loc3_.x;
         _loc6_.y = _loc3_.y;
      }
      
      private function setTittles(param1:Sprite, param2:TipsSceneInfo, param3:Boolean = false) : void
      {
         var _loc6_:TipsTittleInfo = null;
         var _loc7_:Sprite = null;
         var _loc8_:TextFormat = null;
         var _loc9_:TextField = null;
         var _loc10_:Vector.<TipsTxtUnitInfo> = null;
         var _loc11_:TipsTxtUnitInfo = null;
         var _loc12_:Sprite = null;
         var _loc13_:TextFormat = null;
         var _loc14_:TextField = null;
         this.heigthUnitNum = 0;
         var _loc4_:Sprite = param1["cc"];
         var _loc5_:Vector.<TipsTittleInfo> = param2.tittleVec;
         for each(_loc6_ in _loc5_)
         {
            if(this.heigthUnitNum != 0)
            {
               this.heigthUnitNum += 1.3;
               if(!param3)
               {
                  _loc12_ = MapServiceUtil.getInstance("mmo.map.tips.LineRes");
                  this.addDisplayObj2TipsAccordingCC(_loc12_,param1,_loc4_,TITTLE_LINE_START_X_FROM_CC);
               }
            }
            if(!param3)
            {
               this.heigthUnitNum += 0.2;
            }
            else
            {
               this.heigthUnitNum += 0.4;
            }
            _loc7_ = this.getTittleIcon(_loc6_,param3);
            if(param3)
            {
               this.addDisplayObj2TipsAccordingCC(_loc7_,param1,_loc4_,AREA_ICON_START_X_FROM_CC,AREA_LINE_HEIGHT,AREA_LINE_GAP,AREA_START_Y_FROM_CC);
               _loc8_ = this.buildTextFormat(TEXT_DEFAULT_COLOR,TEXT_AREA_SIZE,false,true);
               this.heigthUnitNum -= 0.2;
            }
            else
            {
               this.addDisplayObj2TipsAccordingCC(_loc7_,param1,_loc4_,TITTLE_ICON_START_X_FROM_CC);
               _loc8_ = this.buildTextFormat(TEXT_DEFAULT_COLOR,TEXT_DEFAULT_SIZE,true);
            }
            _loc9_ = this.buildAndSetText(_loc6_.name,_loc8_,TXT_MAX_WIDTHS[1]);
            if(param3)
            {
               this.addDisplayObj2TipsAccordingCC(_loc9_,param1,_loc4_,AREA_TXT_START_X_FROM_CC,AREA_LINE_HEIGHT,AREA_LINE_GAP,AREA_START_Y_FROM_CC);
            }
            else
            {
               this.addDisplayObj2TipsAccordingCC(_loc9_,param1,_loc4_);
            }
            _loc10_ = _loc6_.txtUnitInfoVec;
            for each(_loc11_ in _loc10_)
            {
               ++this.heigthUnitNum;
               _loc13_ = this.buildTextFormat(_loc11_.fillColor,_loc11_.size);
               _loc14_ = this.buildAndSetText(_loc11_.content,_loc13_,TXT_MAX_WIDTHS[1]);
               this.addDisplayObj2TipsAccordingCC(_loc14_,param1,_loc4_);
            }
         }
      }
      
      private function addDisplayObj2TipsAccordingCC(param1:DisplayObject, param2:Sprite, param3:Sprite, param4:int = 30, param5:int = 14, param6:int = 1, param7:int = 1) : void
      {
         param1.x = param3.x + param4;
         param1.y = param3.y + param7 + this.heigthUnitNum * (param6 + param5);
         param2.addChild(param1);
      }
      
      private function getTittleIcon(param1:TipsTittleInfo, param2:Boolean = false) : Sprite
      {
         var _loc3_:* = param1.iconType;
         if(param2)
         {
            return MapServiceUtil.loadSceneIcon(_loc3_,35,35);
         }
         return MapServiceUtil.loadSceneIcon(_loc3_,15,15);
      }
      
      private function ajustContentHeight(param1:Sprite, param2:Number) : void
      {
         var _loc3_:Sprite = param1["bgcc"];
         var _loc4_:Sprite = param1["cc"];
         var _loc5_:Sprite = param1["topBar"];
         CC_POINT.x = _loc4_.x;
         CC_POINT.y = _loc4_.y;
         TOP_BAR_POINT.x = _loc5_.x;
         TOP_BAR_POINT.y = _loc5_.y;
         TOP_BG_HEIGHT_GAP = _loc3_.height - _loc4_.height;
         var _loc6_:int = _loc4_.height;
         var _loc7_:int = _loc3_.height;
         var _loc8_:int = _loc4_.width;
         var _loc9_:int = _loc3_.width;
         var _loc10_:Number = param2 / _loc6_;
         _loc4_.height = _loc6_ * _loc10_ + LINE_GAP * 5;
         _loc4_.width = _loc8_;
         _loc3_.height = _loc4_.height + TOP_BG_HEIGHT_GAP;
         _loc3_.width = _loc9_;
         this.resetBgccAndCcAndTopBar(_loc5_,_loc4_,_loc3_);
      }
      
      private function resetBgccAndCcAndTopBar(param1:Sprite, param2:Sprite, param3:Sprite) : void
      {
         param2.x = CC_POINT.x;
         param2.y = CC_POINT.y;
         param3.x = 0;
         param3.y = 0;
         param1.x = TOP_BAR_POINT.x;
         param1.y = TOP_BAR_POINT.y;
      }
      
      private function caculateCCHeight(param1:TipsSceneInfo, param2:Boolean = false) : Number
      {
         var _loc3_:Number = NaN;
         var _loc5_:TipsTittleInfo = null;
         var _loc6_:Vector.<TipsTxtUnitInfo> = null;
         var _loc7_:TipsTxtUnitInfo = null;
         this.heigthUnitNum = 0;
         var _loc4_:Vector.<TipsTittleInfo> = param1.tittleVec;
         for each(_loc5_ in _loc4_)
         {
            if(this.heigthUnitNum == 0)
            {
               this.heigthUnitNum += 1;
            }
            else
            {
               this.heigthUnitNum += 1.5;
            }
            _loc6_ = _loc5_.txtUnitInfoVec;
            for each(_loc7_ in _loc6_)
            {
               ++this.heigthUnitNum;
            }
         }
         if(!param2)
         {
            _loc3_ = TITTLE_START_Y_FROM_CC + (LINE_HEIGHT + LINE_GAP) * this.heigthUnitNum + LINE_GAP * 5;
         }
         else
         {
            _loc3_ = AREA_START_Y_FROM_CC + (AREA_LINE_HEIGHT + AREA_LINE_GAP) * this.heigthUnitNum + LINE_GAP * 5;
         }
         return _loc3_;
      }
      
      private function buildTextFormat(param1:String, param2:int, param3:Boolean = false, param4:Boolean = false) : TextFormat
      {
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.bold = param3;
         _loc5_.color = param1;
         _loc5_.size = param2;
         if(param2 > TEXT_DEFAULT_SIZE && !param4)
         {
            _loc5_.font = TEXT_DEFAULT_FONT;
            _loc5_.color = TOP_BAR_FONT_COLOR;
            _loc5_.align = "center";
         }
         else
         {
            _loc5_.font = TEXT_DEFAULT_FONT;
         }
         return _loc5_;
      }
      
      private function buildAndSetText(param1:String, param2:TextFormat, param3:int) : TextField
      {
         var _loc4_:TextField = new TextField();
         _loc4_.multiline = false;
         _loc4_.width = param3;
         _loc4_.defaultTextFormat = param2;
         _loc4_.text = Translator.translate(param1);
         _loc4_.setTextFormat(param2);
         return _loc4_;
      }
   }
}

