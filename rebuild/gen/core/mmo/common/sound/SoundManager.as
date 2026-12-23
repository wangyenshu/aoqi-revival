// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.sound
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   import flash.net.URLRequest;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.loader.scheduler.VersManager;
   
   public class SoundManager extends EventDispatcher
   {
      
      private static var _instance:SoundManager;
      
      private static const soundName:String = "u_s";
      
      private var fileName:String;
      
      private var backgroundMusic:Sound;
      
      private var backgroundMusicChanel:SoundChannel;
      
      private var volume:Number;
      
      private var loop:Boolean;
      
      private var closeSound:Boolean;
      
      public function SoundManager()
      {
         super();
         var _loc1_:Object = LocalStore.getValue(UserInfo.userName,soundName);
         if(_loc1_ != null)
         {
            this.closeSound = Boolean(_loc1_);
         }
         else
         {
            this.closeSound = false;
         }
      }
      
      public static function get instance() : SoundManager
      {
         if(_instance == null)
         {
            _instance = new SoundManager();
         }
         return _instance;
      }
      
      public function get isClose() : Boolean
      {
         return this.closeSound;
      }
      
      public function get currentMusic() : String
      {
         return this.fileName;
      }
      
      public function playBackgroundMusic(param1:String, param2:Number = 1, param3:Boolean = true) : void
      {
         if(this.isClose)
         {
            return;
         }
         if(param1 == null)
         {
            this.stopBackgroundMusic();
            return;
         }
         if(param1 == this.fileName && this.backgroundMusicChanel != null)
         {
            return;
         }
         this.loop = param3;
         this.fileName = param1;
         this.volume = param2;
         this.stopBackgroundMusic();
         this.fileName = param1;
         this.backgroundMusic = new Sound();
         this.backgroundMusic.addEventListener(Event.COMPLETE,this.onLoadSound);
         this.backgroundMusic.addEventListener(IOErrorEvent.IO_ERROR,this.onIoError);
         var _loc4_:URLRequest = VersManager.getVerURLRequest(param1);
         this.backgroundMusic.load(_loc4_);
      }
      
      private function onLoadSound(param1:Event) : void
      {
         this.playBackSound();
      }
      
      private function playBackSound() : void
      {
         if(this.isClose)
         {
            return;
         }
         var _loc1_:SoundTransform = new SoundTransform(this.volume,0);
         this.backgroundMusicChanel = this.backgroundMusic.play(0,0,_loc1_);
         if(this.backgroundMusicChanel != null)
         {
            this.backgroundMusicChanel.addEventListener(Event.SOUND_COMPLETE,this.soundComplete);
         }
      }
      
      private function soundComplete(param1:Event) : void
      {
         if(this.loop)
         {
            this.playBackSound();
         }
         else
         {
            this.fileName = null;
         }
         this.dispatchEvent(new Event(Event.SOUND_COMPLETE));
      }
      
      private function onIoError(param1:Event) : void
      {
         this.fileName = null;
      }
      
      public function stopBackgroundMusic() : void
      {
         this.fileName = null;
         if(this.backgroundMusicChanel != null)
         {
            this.backgroundMusicChanel.stop();
            this.backgroundMusicChanel.removeEventListener(Event.SOUND_COMPLETE,this.soundComplete);
            this.backgroundMusicChanel = null;
         }
         if(this.backgroundMusic != null)
         {
            this.backgroundMusic.removeEventListener(Event.COMPLETE,this.onLoadSound);
            this.backgroundMusic.removeEventListener(IOErrorEvent.IO_ERROR,this.onIoError);
            this.backgroundMusic = null;
         }
      }
      
      public function switchMusic(param1:Boolean) : void
      {
         LocalStore.setValue(UserInfo.userName,param1,soundName);
         this.closeSound = param1;
         if(param1)
         {
            this.stopBackgroundMusic();
         }
         else
         {
            this.dispatchEvent(new SoundManagerEvent(SoundManagerEvent.ON_SWITCH_ON));
         }
      }
   }
}

