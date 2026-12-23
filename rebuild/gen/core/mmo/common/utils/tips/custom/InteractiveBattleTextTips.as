// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import com.adobe.utils.StringUtil;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.aoqi.component.text.AQInteractiveBattleTextWrap;
   import mmo.interfaces.tips.ITipsInteract;
   
   public class InteractiveBattleTextTips extends Sprite implements ITipsInteract
   {
      
      private static const MAIN_GAP:Number = 3;
      
      private static const SIDE_GAP:Number = 6;
      
      private var _mainRes:Sprite;
      
      private var _sideBlocks:Array = [];
      
      private var _spBase:Sprite;
      
      private var _passWords:Array = [];
      
      public function InteractiveBattleTextTips()
      {
         super();
      }
      
      public function setAllPassWords(param1:Array) : void
      {
         this._passWords = param1.concat();
      }
      
      public function setMain(param1:Sprite, param2:String, param3:String) : void
      {
         this._mainRes = param1;
         addChild(this._mainRes);
         this.setBlock(param1,param2,param3,false);
      }
      
      public function addSide(param1:Sprite, param2:String, param3:String) : void
      {
         param1.x = this._mainRes.width + MAIN_GAP;
         param1.y = this.totalSizeHeight();
         this._sideBlocks.push(param1);
         addChild(param1);
         this.setBlock(param1,param2,param3,true);
      }
      
      private function totalSizeHeight() : Number
      {
         var h:Number = NaN;
         h = 0;
         this._sideBlocks.forEach(function(param1:Sprite, ... rest):void
         {
            h += param1.height + SIDE_GAP;
         });
         return h;
      }
      
      public function drawBase() : void
      {
         if(this._sideBlocks.length <= 0)
         {
            return;
         }
         this._spBase = new Sprite();
         this._spBase.graphics.beginFill(0,0.01);
         this._spBase.graphics.drawRect(0,0,this._mainRes.width + MAIN_GAP + this._sideBlocks[0].width,Math.max(this._mainRes.height,this.totalSizeHeight()));
         this._spBase.graphics.endFill();
         addChildAt(this._spBase,0);
      }
      
      protected function setBlock(param1:Sprite, param2:String, param3:String, param4:Boolean) : void
      {
         var wrap:AQInteractiveBattleTextWrap = null;
         var spBlock:Sprite = param1;
         var title:String = param2;
         var plainText:String = param3;
         var highlighted:Boolean = param4;
         var txtTitle:TextField = spBlock["txtTitle"];
         txtTitle.htmlText = highlighted ? StringUtil.format("<font color=\'%s\'>%s</font>","#00ffff",title) : title;
         wrap = new AQInteractiveBattleTextWrap(spBlock);
         wrap.setHighlight("#00ffff");
         wrap.addRemovingWords(title);
         this._passWords.forEach(function(param1:String, ... rest):void
         {
            wrap.addRemovingWords(param1);
         });
         wrap.setText(plainText);
         wrap.render();
         this.resize(spBlock);
      }
      
      protected function resize(param1:Sprite) : void
      {
         var _loc2_:Sprite = param1["mcBack"];
         var _loc3_:TextField = param1["txt"];
         _loc3_.height = _loc3_.numLines * 16 + 2;
         _loc2_.height = _loc3_.y + _loc3_.height + 10;
         _loc2_.y = 0;
      }
   }
}

