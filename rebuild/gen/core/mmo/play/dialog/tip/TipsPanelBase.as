// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog.tip
{
   import flash.system.ApplicationDomain;
   
   public class TipsPanelBase
   {
      
      public var model:TipsBaseModel;
      
      public var panel:TipsWorkPanel;
      
      private var argArray:*;
      
      private var showCallback:Function;
      
      private var thisArg:*;
      
      public function TipsPanelBase()
      {
         super();
         this.model = new TipsBaseModel();
      }
      
      public function addShowCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         this.showCallback = param1;
         this.argArray = param2;
         this.thisArg = param3;
      }
      
      public function attachTiredTip(param1:Object) : TipsPanelBase
      {
         this.model.attachTireTipObj = param1;
         return this;
      }
      
      public function setArtNum(param1:String, param2:int) : TipsPanelBase
      {
         this.model.addArtNum(param1,param2);
         return this;
      }
      
      public function setFrame(param1:String, param2:int) : TipsPanelBase
      {
         this.model.addFrame(param1,param2);
         return this;
      }
      
      public function setProp(param1:int, param2:Function = null, param3:Function = null, param4:Function = null, param5:int = 0, param6:int = 0) : TipsPanelBase
      {
         this.model.okCallback = param2;
         this.model.cancelCallback = param3;
         this.model.oneKeyCallback = param4;
         this.model.type = param1;
         this.model.needDiamond = param6;
         this.model.needGold = param5;
         return this;
      }
      
      public function setText(param1:String, param2:String) : TipsPanelBase
      {
         this.model.addText(param1,param2);
         return this;
      }
      
      public function setTextNum(param1:String, param2:int) : TipsPanelBase
      {
         this.model.addTextNum(param1,param2);
         return this;
      }
      
      public function setUserFunction(param1:String, param2:Function) : TipsPanelBase
      {
         this.model.addUserFunction(param1,param2);
         return this;
      }
      
      public function showPanel(param1:String, param2:String, param3:Boolean = true, param4:int = 4) : void
      {
         this.panel = new TipsWorkPanel(param1,param2,this.model);
         this.panel.addShowPanelEndFunc(this.showCallback,this.argArray,this.thisArg);
         this.panel.show(param3,param4);
      }
      
      public function showAutoPanelByDomain(param1:String, param2:String, param3:ApplicationDomain) : void
      {
         this.panel = new TipsWorkPanel(param1,param2,this.model);
         this.panel.addShowPanelEndFunc(this.showCallback,this.argArray,this.thisArg);
         this.panel.showAutoPanelByDomain(param3);
      }
   }
}

