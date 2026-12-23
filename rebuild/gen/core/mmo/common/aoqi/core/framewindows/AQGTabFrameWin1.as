// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.core.framewindows
{
   import com.fairygui.GImage;
   import com.fairygui.UIPackage;
   import flash.display.BitmapData;
   
   public class AQGTabFrameWin1 extends AQGTabFrameBase
   {
      
      public static const DefaultURL:String = "common/framewindow/framewindow1_res";
      
      protected var bgUrl:String;
      
      protected var autoReleaseBgUrl:Boolean;
      
      public function AQGTabFrameWin1(param1:* = "common/framewindow/framewindow1_res", param2:String = "FrameWindow1")
      {
         super(param1,param2);
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
      }
      
      override protected function setTitle(param1:String) : *
      {
         setText("txtTitle",param1 || "");
         return this;
      }
      
      override protected function setIcon(param1:String, param2:String) : *
      {
         var uiPackage:* = undefined;
         var imgIcon:* = undefined;
         var iconUrl:String = param1;
         var name:String = param2;
         uiPackage = UIPackage.getPackage(iconUrl.replace(".fui",""));
         imgIcon = getChildEx("imgIcon") as GImage;
         uiPackage.addCallback(name,function():*
         {
            var _loc1_:* = uiPackage.getImage(name) as BitmapData;
            imgIcon.texture = _loc1_;
            imgIcon.setSize(_loc1_.width,_loc1_.height);
         });
         return this;
      }
      
      protected function setBgUrl(param1:String, param2:Boolean = true) : void
      {
         this.bgUrl = param1;
         this.autoReleaseBgUrl = param2;
         getChildEx("bgLoader").asLoader.url = param1;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(Boolean(this.bgUrl) && this.autoReleaseBgUrl)
         {
         }
      }
   }
}

