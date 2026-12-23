// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.radiobox
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class RadioBox
   {
      
      private var panel:Sprite;
      
      private var total:int;
      
      private var selectMcs:Array = [];
      
      private var selected:int;
      
      private const PREFIX:String = "c";
      
      public function RadioBox(param1:Sprite, param2:int)
      {
         super();
         this.panel = param1;
         this.total = param2;
         this.initComponent();
         this.initListener();
      }
      
      private function initComponent() : void
      {
         var _loc2_:MovieClip = null;
         var _loc1_:int = 0;
         while(_loc1_ < this.total)
         {
            _loc2_ = this.panel.getChildByName(this.PREFIX + _loc1_) as MovieClip;
            _loc2_.gotoAndStop(1);
            _loc2_.buttonMode = true;
            this.selectMcs.push(_loc2_);
            _loc1_++;
         }
         this.selected = -1;
      }
      
      private function initListener() : void
      {
         var _loc1_:MovieClip = null;
         for each(_loc1_ in this.selectMcs)
         {
            _loc1_.addEventListener(MouseEvent.CLICK,this.onBtnClick);
         }
      }
      
      private function onBtnClick(param1:MouseEvent) : void
      {
         var _loc2_:int = this.selectMcs.indexOf(param1.currentTarget as MovieClip);
         if(_loc2_ == this.selected)
         {
            return;
         }
         this.setSelect(_loc2_);
      }
      
      private function setSelect(param1:int) : void
      {
         if(this.selected != -1)
         {
            (this.selectMcs[this.selected] as MovieClip).gotoAndStop(1);
         }
         this.selected = param1;
         (this.selectMcs[this.selected] as MovieClip).gotoAndStop(2);
      }
      
      public function getSelected() : int
      {
         return this.selected + 1;
      }
   }
}

