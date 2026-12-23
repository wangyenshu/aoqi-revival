// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog
{
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.NumberUtil;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.region.Translator;
   
   public class ResSeriesOfSetChildFuns
   {
      
      private var _res:DisplayObjectContainer;
      
      private var _setResPacker:SetResPacker;
      
      public function ResSeriesOfSetChildFuns(param1:DisplayObjectContainer)
      {
         super();
         this._res = param1;
         this._setResPacker = new SetResPacker(this._res);
      }
      
      public function get res() : DisplayObjectContainer
      {
         return this._res;
      }
      
      public function setTextField(param1:*, param2:*, param3:* = null) : TextField
      {
         var _loc4_:Array = [];
         if(param3 != null)
         {
            _loc4_.push(param3);
         }
         _loc4_.push(param1);
         this._setResPacker.setText(_loc4_,param2);
         return this._setResPacker.getChild(_loc4_) as TextField;
      }
      
      public function setArtNum(param1:*, param2:int, param3:* = null) : MovieClip
      {
         var _loc4_:MovieClip = this.findChildByName(param1,param3) as MovieClip;
         if(Boolean(_loc4_))
         {
            NumberUtil.instance.setArtNum(_loc4_,param2);
         }
         return _loc4_;
      }
      
      public function setMcFrame(param1:*, param2:Object, param3:* = null) : MovieClip
      {
         var _loc4_:MovieClip = this.findChildByName(param1,param3) as MovieClip;
         if(Boolean(_loc4_))
         {
            _loc4_.gotoAndStop(param2);
         }
         return _loc4_;
      }
      
      public function changeStateAndTipByCondition(param1:*, param2:Boolean, param3:String, param4:String = "", param5:* = null) : *
      {
         var _loc6_:* = this.findChildByName(param1,param5);
         if(param2)
         {
            this.interactHelper.applyGrayWithTips(_loc6_,param3);
         }
         else
         {
            this.interactHelper.clearFiltersWithTips(_loc6_,param4);
         }
         return _loc6_;
      }
      
      public function setMaterialTip(param1:*, param2:* = null) : Sprite
      {
         var _loc3_:Sprite = this.findChildByName(param1,param2) as Sprite;
         if(Boolean(_loc3_))
         {
            TipsHelper.addSingleConainerMaterialsTips(_loc3_,true);
         }
         return _loc3_;
      }
      
      public function setNormalTips(param1:*, param2:String, param3:String, param4:Boolean = true, param5:* = null) : InteractiveObject
      {
         var _loc6_:InteractiveObject = this.findChildByName(param1,param5) as InteractiveObject;
         if(Boolean(_loc6_))
         {
            if(param4)
            {
               TipsManager.getInstance().removeTips(_loc6_);
               if(StringUtil.isNullOrEmpty(param2))
               {
                  param3 = Translator.translate(param3);
                  TipsManager.getInstance().addTips(_loc6_,param3);
               }
               else
               {
                  param2 = Translator.translate(param2);
                  param3 = Translator.translate(param3);
                  TipsManager.getInstance().addComplexTips(_loc6_,param2,param3);
               }
            }
            else
            {
               TipsManager.getInstance().removeTips(_loc6_);
            }
         }
         return _loc6_;
      }
      
      public function setButtonMode(param1:*, param2:Boolean, param3:* = null) : Sprite
      {
         var _loc4_:Sprite = this.findChildByName(param1,param3) as Sprite;
         if(Boolean(_loc4_))
         {
            _loc4_.buttonMode = param2;
         }
         return _loc4_;
      }
      
      public function setMouseEnable(param1:*, param2:Boolean, param3:* = null) : InteractiveObject
      {
         var _loc4_:InteractiveObject = this.findChildByName(param1,param3) as InteractiveObject;
         if(Boolean(_loc4_))
         {
            _loc4_.mouseEnabled = param2;
            if(_loc4_ is SimpleButton)
            {
               SimpleButton(_loc4_).enabled = param2;
            }
         }
         return _loc4_;
      }
      
      public function setMouseChildrenEnable(param1:*, param2:Boolean, param3:* = null) : DisplayObjectContainer
      {
         var _loc4_:DisplayObjectContainer = this.findChildByName(param1,param3) as DisplayObjectContainer;
         if(Boolean(_loc4_))
         {
            _loc4_.mouseChildren = param2;
         }
         return _loc4_;
      }
      
      public function setDisplayObjVisible(param1:*, param2:Boolean, param3:* = null) : DisplayObject
      {
         var _loc4_:DisplayObject = this.findChildByName(param1,param3) as DisplayObject;
         if(Boolean(_loc4_))
         {
            _loc4_.visible = param2;
         }
         return _loc4_;
      }
      
      public function setHyperLinkText(param1:*, param2:String, param3:*, param4:* = null) : TextField
      {
         var _loc5_:TextField = this.findChildByName(param1,param4) as TextField;
         if(Boolean(_loc5_))
         {
            _loc5_.htmlText = "<a href=\"event:" + param2 + "\"><u>" + Translator.translate(param3 + "") + "</u></a>";
         }
         return _loc5_;
      }
      
      public function setLocation(param1:*, param2:Number, param3:Number, param4:* = null) : DisplayObject
      {
         var _loc5_:* = this.findChildByName(param1,param4);
         if(Boolean(_loc5_))
         {
            DisplayObject(_loc5_).x = param2;
            DisplayObject(_loc5_).y = param3;
         }
         return _loc5_;
      }
      
      public function setHtmlTextField(param1:*, param2:*, param3:* = null) : TextField
      {
         var _loc4_:TextField = this.findChildByName(param1,param3) as TextField;
         if(Boolean(_loc4_))
         {
            _loc4_.htmlText = Translator.translate(param2 + "");
         }
         return _loc4_;
      }
      
      public function findChildByName(param1:*, param2:* = null) : *
      {
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         if(param1 is DisplayObject)
         {
            _loc3_ = param1;
         }
         else
         {
            if(param2 == null)
            {
               _loc4_ = this._res;
            }
            else
            {
               _loc4_ = param2;
            }
            if(param1 is String && String(param1).indexOf(".") != -1)
            {
               _loc5_ = param1.split(".");
               _loc6_ = 0;
               while(_loc6_ < _loc5_.length)
               {
                  _loc4_ = _loc4_[_loc5_[_loc6_]];
                  _loc6_++;
               }
            }
            else
            {
               _loc4_ = _loc4_[param1];
            }
            _loc3_ = _loc4_;
         }
         return _loc3_;
      }
      
      private function get interactHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
   }
}

