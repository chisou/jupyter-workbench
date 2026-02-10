FROM python:3.13-slim

ENV PYTHONUNBUFFERED=1
ENV LANG=C.UTF-8

RUN apt-get update && apt-get -y upgrade

RUN mkdir /work
RUN pip install --upgrade pip
RUN pip install --no-cache-dir \
	jupyterlab \
	ipywidgets \
	tqdm \
	paho-mqtt \
	scipy \
	openpyxl \
	seaborn
# Add latest version of c8y_api, invalidate cache if there is news on this web page
ADD "https://pypi.org/rss/project/c8y-api/releases.xml" c8y_api_versions
RUN pip install --no-cache-dir --pre c8y_api[filters]

EXPOSE 8888
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root", "--notebook-dir=/work", "--NotebookApp.token=''"]
