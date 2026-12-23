// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.sound
{
   import flash.events.Event;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   
   public class SoundPlayer
   {
      
      private var sound:Sound;
      
      public var soundChannel:SoundChannel;
      
      private var loop:Boolean = false;
      
      private var sndTransform:SoundTransform;
      
      private var stoped:Boolean = false;
      
      public function SoundPlayer(param1:Sound)
      {
         super();
         this.sound = param1;
      }
      
      public function play(param1:Boolean = false, param2:Number = 1) : void
      {
         if(SoundManager.instance.isClose)
         {
            return;
         }
         this.loop = param1;
         this.stoped = false;
         this.sndTransform = new SoundTransform(param2,0);
         this.soundChannel = this.sound.play(0,0,this.sndTransform);
         if(this.loop && this.soundChannel != null)
         {
            this.soundChannel.addEventListener(Event.SOUND_COMPLETE,this.onComplete);
         }
      }
      
      private function onComplete(param1:Event) : void
      {
         this.soundChannel.removeEventListener(Event.SOUND_COMPLETE,this.onComplete);
         this.soundChannel = null;
         if(this.loop && !this.stoped)
         {
            this.play(this.loop,this.sndTransform.volume);
         }
      }
      
      public function stop() : void
      {
         this.stoped = true;
         if(this.soundChannel != null)
         {
            this.soundChannel.stop();
            this.soundChannel = null;
         }
      }
      
      public function dispose() : void
      {
         this.stop();
         this.sound = null;
      }
   }
}

