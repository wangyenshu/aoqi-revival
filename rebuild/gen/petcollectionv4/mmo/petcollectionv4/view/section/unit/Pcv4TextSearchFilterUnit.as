// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view.section.unit
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GButton;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.GTextInput;
   import flash.display.DisplayObject;
   import flash.events.FocusEvent;
   import flash.events.MouseEvent;
   import mmo.common.event.EnterFrameManager;
   import mmo.loader.layer.LayerManager;
   import mmo.petcollectionv4.logic.IPcv4Logic;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   import mmo.petcollectionv4.view.section.Pcv4ResWrap;
   import mmo.play.dialog.InteractUtil;
   
   public class Pcv4TextSearchFilterUnit extends Pcv4ResWrap implements IPcv4Logic
   {
      
      private static const DELAY_FRAME:int = 20;
      
      private var _onFilterChanged:Function;
      
      private var _latestInput:String = "";
      
      private var _latestSearch:String = "";
      
      private var _counter:int = 0;
      
      private var _btnClear:GButton;
      
      public function Pcv4TextSearchFilterUnit(param1:GComponent, param2:Function)
      {
         super(param1);
         this._onFilterChanged = param2;
         this.addListeners();
         this.update();
      }
      
      private function addListeners() : void
      {
         this.gText.addEventListener(FocusEvent.FOCUS_IN,this.onInputFocusIn);
         this.gText.addEventListener(FocusEvent.FOCUS_OUT,this.onInputFocusOut);
         EnterFrameManager.instance.registerFun(this.onSearchTrigger,null,1);
         this._btnClear = res.getChild("btnClear") as GButton;
         this._btnClear.addEventListener(MouseEvent.CLICK,this.onClickClear);
      }
      
      private function onClickClear(param1:MouseEvent) : void
      {
         this.gText.displayObject.stage.focus = null;
         this.clear();
      }
      
      private function update() : void
      {
         res.setFrame("",this.searchingValue != "" ? 2 : 1);
      }
      
      private function get gText() : GTextInput
      {
         return res.getChild("txtInput").asTextInput;
      }
      
      private function get searchingValue() : String
      {
         return this.gText.text;
      }
      
      public function clear() : void
      {
         this.gText.text = "";
         this.onFilterChanged();
      }
      
      public function onFilterChanged() : void
      {
         if(this.searchingValue == this._latestSearch)
         {
            return;
         }
         this._latestSearch = this.searchingValue;
         InteractUtil.applyCallback(this._onFilterChanged,[this._latestSearch]);
      }
      
      private function onInputFocusIn(param1:FocusEvent) : void
      {
         LayerManager.stage.addEventListener(MouseEvent.MOUSE_DOWN,this.onClickOthers);
      }
      
      private function onInputFocusOut(param1:FocusEvent) : void
      {
         LayerManager.stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.onClickOthers);
      }
      
      private function onClickOthers(param1:MouseEvent) : void
      {
         if(GObject.cast(param1.target as DisplayObject) != this.gText)
         {
            if(this.gText.onStage)
            {
               this.gText.displayObject.stage.focus = null;
            }
         }
      }
      
      private function onSearchTrigger() : void
      {
         this.update();
         if(this.searchingValue == this._latestInput)
         {
            ++this._counter;
            if(this._counter >= Pcv4TextSearchFilterUnit.DELAY_FRAME)
            {
               this.onFilterChanged();
               this._counter = 0;
            }
         }
         else
         {
            this._latestInput = this.searchingValue;
            this._counter = 0;
         }
      }
      
      public function using() : Boolean
      {
         return true;
      }
      
      public function output(param1:*) : Boolean
      {
         if(param1 is Pcv4Behalf)
         {
         }
         return false;
      }
      
      public function accept(param1:Pcv4Behalf) : Boolean
      {
         if(StringUtil.isNullOrEmpty(this._latestInput))
         {
            return true;
         }
         var _loc2_:String = param1.dicData.orgName + param1.dicData.matchWords;
         return _loc2_.indexOf(this.searchingValue) != -1;
      }
      
      override public function dispose() : void
      {
         EnterFrameManager.instance.removeFun(this.onSearchTrigger);
         LayerManager.stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.onClickOthers);
         this.gText.removeEventListener(FocusEvent.FOCUS_IN,this.onInputFocusIn);
         this.gText.removeEventListener(FocusEvent.FOCUS_OUT,this.onInputFocusOut);
         if(Boolean(this._btnClear))
         {
            this._btnClear.removeEventListener(MouseEvent.CLICK,this.onClickClear);
            this._btnClear = null;
         }
         this._onFilterChanged = null;
         super.dispose();
      }
   }
}

