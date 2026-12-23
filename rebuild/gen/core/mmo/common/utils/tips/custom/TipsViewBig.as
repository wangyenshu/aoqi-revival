// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.interfaces.tips.ITipsViewComplex;
   import mmo.region.Translator;
   
   public class TipsViewBig extends Sprite implements ITipsViewComplex
   {
      
      private var _res:Sprite;
      
      public function TipsViewBig()
      {
         super();
      }
      
      public function setTipsRes(param1:Sprite) : void
      {
         this._res = param1;
         this.addChild(this._res);
         this._res.mouseEnabled = false;
         this._res.mouseChildren = false;
      }
      
      public function setMessage(param1:String) : void
      {
         if(this._res == null)
         {
            return;
         }
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.align = TextFormatAlign.LEFT;
         var _loc3_:TextField = this._res.getChildByName("txtmessagetitle") as TextField;
         _loc3_.setTextFormat(_loc2_);
         _loc3_.htmlText = Translator.translate(param1);
         _loc3_.selectable = false;
         _loc3_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_.x = 6;
         _loc3_.y = 5;
      }
      
      public function setMessageContent(param1:String) : void
      {
         if(this._res == null)
         {
            return;
         }
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.align = TextFormatAlign.LEFT;
         var _loc3_:TextField = this._res.getChildByName("txtmessagetitle") as TextField;
         var _loc4_:TextField = this._res.getChildByName("txtmessagecontent") as TextField;
         _loc4_.setTextFormat(_loc2_);
         _loc4_.multiline = true;
         _loc4_.selectable = false;
         _loc4_.width = _loc3_.width < 150 ? 150 : _loc3_.width;
         _loc4_.autoSize = TextFieldAutoSize.LEFT;
         _loc4_.htmlText = Translator.translate(param1);
         _loc4_.x = _loc3_.x;
         _loc4_.y = _loc3_.y + _loc3_.height;
         var _loc5_:Sprite = this._res.getChildByName("mcborder") as Sprite;
         _loc5_.width = (_loc3_.width > _loc4_.width ? _loc3_.width : _loc4_.width) + 8;
         _loc5_.height = _loc3_.height + _loc4_.height + 10;
      }
      
      public function setTitleColor(param1:uint) : void
      {
         if(this._res == null)
         {
            return;
         }
         var _loc2_:TextField = this._res.getChildByName("txtmessagetitle") as TextField;
         _loc2_.textColor = param1;
      }
   }
}

