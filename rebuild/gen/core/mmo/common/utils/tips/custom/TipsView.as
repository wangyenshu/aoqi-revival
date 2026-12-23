// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.interfaces.tips.ITipsView;
   import mmo.region.Translator;
   
   public class TipsView extends Sprite implements ITipsView
   {
      
      private var _res:Sprite;
      
      public function TipsView()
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
         _loc2_.align = TextFormatAlign.CENTER;
         var _loc3_:TextField = this._res.getChildByName("txtmessage") as TextField;
         _loc3_.setTextFormat(_loc2_);
         _loc3_.htmlText = Translator.translate(param1);
         _loc3_.selectable = false;
         _loc3_.autoSize = TextFieldAutoSize.CENTER;
         _loc3_.x = -_loc3_.width / 2;
         var _loc4_:Sprite = this._res.getChildByName("mcborder") as Sprite;
         _loc4_.width = _loc3_.width + 22;
         _loc4_.x = -_loc4_.width / 2;
         _loc4_.height = _loc3_.numLines * 16 + 8;
      }
      
      public function setTitleColor(param1:uint) : void
      {
         if(this._res == null)
         {
            return;
         }
         var _loc2_:TextField = this._res.getChildByName("txtmessage") as TextField;
         _loc2_.textColor = param1;
      }
   }
}

