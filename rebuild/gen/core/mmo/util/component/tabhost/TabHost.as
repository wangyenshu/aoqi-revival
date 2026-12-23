// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.tabhost
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   
   public class TabHost extends EventDispatcher
   {
      
      private var tabHost:Sprite;
      
      private var tabs:Vector.<MovieClip>;
      
      private const TAB_PREFIX:String = "tab";
      
      private var selected:int = -1;
      
      private var tabsNum:int;
      
      public function TabHost(param1:Sprite, param2:int)
      {
         super();
         this.tabHost = param1;
         this.tabsNum = param2;
         this.initComponent();
      }
      
      private function initComponent() : void
      {
         var _loc1_:MovieClip = null;
         this.tabs = new Vector.<MovieClip>(this.tabsNum,true);
         var _loc2_:int = 0;
         while(_loc2_ < this.tabsNum)
         {
            _loc1_ = this.tabHost[this.TAB_PREFIX + _loc2_];
            _loc1_.gotoAndStop(1);
            _loc1_.buttonMode = true;
            this.tabs[_loc2_] = _loc1_;
            _loc1_.addEventListener(MouseEvent.CLICK,this.onTabClick);
            _loc2_++;
         }
      }
      
      private function onTabClick(param1:MouseEvent) : void
      {
         var _loc2_:String = (param1.currentTarget as MovieClip).name;
         var _loc3_:int = int(_loc2_.substr(3));
         if(!this.tabs[_loc3_].mouseChildren)
         {
            return;
         }
         this.setSelected(_loc3_);
      }
      
      public function setSelected(param1:int, param2:Boolean = false) : void
      {
         if(param1 < 0)
         {
            return;
         }
         if(this.selected != param1 || param2)
         {
            if(this.selected != -1)
            {
               this.tabs[this.selected].gotoAndStop(1);
            }
            this.selected = param1;
            this.tabHost.addChild(this.tabs[this.selected]);
            this.tabs[this.selected].gotoAndStop(2);
            dispatchEvent(new TabHostEvent(TabHostEvent.ON_TAB_CHANGE,null));
         }
         else if(!param2)
         {
            this.tabs[this.selected].gotoAndStop(2);
            dispatchEvent(new TabHostEvent(TabHostEvent.ON_CLICK_SAME_TAB,null));
         }
      }
      
      public function getSelected() : int
      {
         return this.selected;
      }
      
      public function resetTabs() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.tabsNum)
         {
            this.tabs[_loc1_].gotoAndStop(1);
            _loc1_++;
         }
      }
   }
}

