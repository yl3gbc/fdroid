FROM satnogs-android-satellites:local
COPY env.sh /home/analog/satnogs/env.sh
COPY build_ogg_vorbis.sh /home/analog/satnogs/build_ogg_vorbis.sh
RUN bash /home/analog/satnogs/build_ogg_vorbis.sh
COPY build_png.sh /home/analog/satnogs/build_png.sh
RUN bash /home/analog/satnogs/build_png.sh
COPY build_json.sh /home/analog/satnogs/build_json.sh
RUN bash /home/analog/satnogs/build_json.sh
COPY build_hamlib.sh /home/analog/satnogs/build_hamlib.sh
RUN bash /home/analog/satnogs/build_hamlib.sh
COPY build_itpp.sh /home/analog/satnogs/build_itpp.sh
RUN bash /home/analog/satnogs/build_itpp.sh
COPY build_gr_satnogs.sh /home/analog/satnogs/build_gr_satnogs.sh
RUN bash /home/analog/satnogs/build_gr_satnogs.sh
