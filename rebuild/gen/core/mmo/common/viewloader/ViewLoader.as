// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.viewloader
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.IOErrorEvent;
   import flash.system.ApplicationDomain;
   import mmo.loader.ErrorThrower;
   import mmo.loader.scheduler.ResScheduler;
   
   public class ViewLoader
   {
      
      private static var _instance:ViewLoader;
      
      private var prepareList:Array = [];
      
      private var isLoading:Boolean;
      
      public function ViewLoader()
      {
         super();
         if(_instance != null)
         {
            throw new Error("ViewLoader is implemented as Singleton!!");
         }
      }
      
      public static function get instance() : ViewLoader
      {
         if(_instance == null)
         {
            _instance = new ViewLoader();
         }
         return _instance;
      }
      
      public function getViewCustom(param1:String, param2:String, param3:Number = 0, param4:Number = 0, param5:Sprite = null) : ViewContainer
      {
         var _loc6_:ViewContainer = null;
         var _loc7_:Class = null;
         if(ApplicationDomain.currentDomain.hasDefinition(param1))
         {
            _loc7_ = ApplicationDomain.currentDomain.getDefinition(param1) as Class;
            return ViewContainer.createView(new _loc7_() as DisplayObject,param3,param4);
         }
         _loc6_ = ViewContainer.creatWaitingView(param3,param4,param5);
         this.addPrepareList(new PrepareView(_loc6_,param1,param2));
         return _loc6_;
      }
      
      private function addPrepareList(param1:PrepareView) : void
      {
         this.prepareList.push(param1);
         if(!this.isLoading)
         {
            this.startLoad();
         }
      }
      
      private function startLoad() : void
      {
         this.isLoading = true;
         this.loadNextFile();
      }
      
      private function endLoad() : void
      {
         this.isLoading = false;
      }
      
      private function loadNextFile() : void
      {
         var _loc1_:PrepareView = null;
         if(this.prepareList.length > 0)
         {
            _loc1_ = this.prepareList[0];
            ResScheduler.getResource(_loc1_.fileName,this.onLoadCompleted,_loc1_.className,this.onLoadError);
         }
         else
         {
            this.endLoad();
         }
      }
      
      private function onLoadCompleted(param1:Object) : void
      {
         var _loc2_:PrepareView = this.prepareList.shift();
         if(!this.tryPrepare(_loc2_))
         {
            this.loadNextFile();
            ErrorThrower.throwError(new Error("error:not get view from file.file:" + _loc2_.fileName + " class:" + _loc2_.className + " " + param1));
         }
         var _loc3_:int = this.prepareList.length - 1;
         while(_loc3_ >= 0)
         {
            _loc2_ = this.prepareList[_loc3_];
            if(this.tryPrepare(_loc2_))
            {
               this.prepareList.splice(_loc3_,1);
            }
            _loc3_--;
         }
         this.loadNextFile();
      }
      
      private function onLoadError(param1:IOErrorEvent) : void
      {
         var _loc2_:PrepareView = this.prepareList.shift();
         this.loadNextFile();
         ErrorThrower.throwError(new Error("load view file error.file:" + _loc2_.fileName + " class:" + _loc2_.className));
      }
      
      private function tryPrepare(param1:PrepareView) : Boolean
      {
         var _loc3_:Class = null;
         var _loc2_:Boolean = ApplicationDomain.currentDomain.hasDefinition(param1.className);
         if(_loc2_)
         {
            _loc3_ = ApplicationDomain.currentDomain.getDefinition(param1.className) as Class;
            param1.viewContainer.setView(new _loc3_() as DisplayObject);
         }
         return _loc2_;
      }
   }
}

